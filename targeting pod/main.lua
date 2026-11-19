m=math

Pi=m.pi
Tau=m.pi*2
Inf=m.huge
Deg=m.pi/180
Sin=m.sin
Cos=m.cos
Tan=m.tan
Acos=m.acos
Asin=m.asin
Atan=m.atan
Sqrt=m.sqrt

Max = m.max
Min = m.min
Floor = m.floor
Ceil = m.ceil
Abs = m.abs

function Clamp(val, min, max) return Min(Max(val, min), max) end
function Lerp(a, b, t) return a + (b - a) * t end
function Map(t, a, b, c, d) return ((t - a) / (b - a)) * (d - c) + c end -- map a-b to c-d according to t
function Round(a) return Floor(a+0.5) end

--- @class vector
--- @field x number The x-coordinate of the vector.
--- @field y number The y-coordinate of the vector.
--- @field z number The z-coordinate of the vector.

--- @function Creates a vector with x, y, and z components
--- @return vector
function Vec(x,y,z)return{x=x,y=y,z=z}end

-- Self explanatory
function Add(A,B)return{x=A.x+B.x,y=A.y+B.y,z=A.z+B.z}end
function Sub(A,B)return{x=A.x-B.x,y=A.y-B.y,z=A.z-B.z}end
function Scale(A,n)return{x=A.x*n,y=A.y*n,z=A.z*n}end
function Dot(A,B)return A.x*B.x+A.y*B.y+A.z*B.z end
function Cross(A,B)return{x=A.y*B.z-A.z*B.y,y=A.z*B.x-A.x*B.z,z=A.x*B.y-A.y*B.x}end

-- Does various things to the length of vectors
function Len(A)return Sqrt(A.x*A.x+A.y*A.y+A.z*A.z)end
function SetLen(A,n)return Scale(Norm(A),n)end
function Norm(A)return Len(A)~=0 and Scale(A,1/Len(A))or{x=0,y=0,z=0}end


--- @function Linearly interpolates between two vectors A and B by t
--- @param A vector The starting vector.
--- @param B vector The ending vector.
--- @param t number The interpolation factor (0 to 1).
--- @return vector
function Lerp(A,B,t)return Add(A,Scale(Sub(B,A),t))end

--- @function Converts physics sensor rotation outputs to a rotation matrix for use in other functions
--- @param rx number The x rotation in radians.
--- @param ry number The y rotation in radians.
--- @param rz number The z rotation in radians.
function IJK(rx,ry,rz)local cx,cy,cz=Cos(rx),Cos(ry),Cos(rz)local sx,sy,sz=Sin(rx),Sin(ry),Sin(rz) return Vec(Vec(cy*cz,cy*sz,-sy),Vec(-cx*sz+sx*sy*cz,cx*cz+sx*sy*sz,sx*cy),Vec(cx*sy*cz+sx*sz,cx*sy*sz-sx*cz,cx*cy))end

-- Projects vectors from global to local space and vice versa
function Local(A,ijk)return Vec(Dot(A, ijk.x),Dot(A, ijk.y),Dot(A, ijk.z))end
function Global(A,ijk)return Add(Scale(ijk.x, A.x),Add(Scale(ijk.y, A.y),Scale(ijk.z, A.z)))end

-- Projects vectors from cartesian to spherical coordinates and vice versa
function Sphere(A)local horizontal = Sqrt(A.x*A.x + A.z*A.z)return Vec(Atan(A.x,A.z), Atan(A.y,horizontal), Len(A))end
function Cartesian(A)local horizontal = Cos(A.y) * A.z return Vec(Sin(A.x) * horizontal, Sin(A.y) * A.z, Cos(A.x) * horizontal)end

SLEW_KEY = property.getBool("Control")

SLEW_RATE_C = property.getNumber("Slew Speed")

lock_point = Vec(0, 0, 0)
laser = Vec(0, 0, 0)

slew_accum_x = 0
slew_accum_y = 0

tracking = false
slewing = false

last_lock_target = false
last_tracking = false
last_slewing = false

last_track = Vec(0, 0, 0)

laser = Vec(0, 0, 0)

zoom = 0.5

function onTick()
    self={x=input.getNumber(1),y=input.getNumber(2),z=input.getNumber(3),rx=input.getNumber(4),ry=input.getNumber(5),rz=input.getNumber(6)}
    self.IJK=IJK(self.rx,self.ry,self.rz)

    if SLEW_KEY == false then
        slew_x = input.getNumber(8)
        slew_y = input.getNumber(9)
    else
        slew_x = input.getNumber(10)
        slew_y = input.getNumber(11)
    end

    slewing = false
    if slew_x ~= 0 or slew_y ~= 0 then
        slewing = true
    end

    slew_rate = Map(zoom, 0.5, 1, 1, 0.05) * SLEW_RATE_C

    lock_target = input.getBool(1)

    zoom_c = 0
    if input.getBool(2) then zoom_c = 0.01 end
    if input.getBool(3) then zoom_c = -0.01 end

    zoom = Clamp(zoom + zoom_c, 0.5, 1)

    laser.z = input.getNumber(7)
    
    if lock_target and not last_lock_target then
        tracking = not tracking
    end

    if tracking == false then
        -- raw
        if last_tracking then
            slew_accum_x = track.x
            slew_accum_y = track.y
        end
        slew_accum_x = Clamp(slew_accum_x + slew_x * slew_rate / 100, -Pi/4, Pi/4)
        slew_accum_y = Clamp(slew_accum_y + slew_y * slew_rate / 100, -Pi/4, Pi/4)

        laser.x = slew_accum_x
        laser.y = slew_accum_y

    else
        -- point track

        -- get the point where the laser is currently pointing
        if (lock_target and not last_lock_target) or (last_slewing and not slewing) then
            slew_accum_x = 0
            slew_accum_y = 0
            lock_point = Add(Global(Cartesian(laser), self.IJK), self)
        end

        track = Sphere(Local(Sub(lock_point, self), self.IJK))
        track_delta = Vec(0, 0, 0)

        if (lock_target and not last_lock_target) or (last_slewing and not slewing) then
            last_track = track
        end

        track_delta.x = track.x - last_track.x
        track_delta.y = track.y - last_track.y

        last_track = track

        track = Add(track, Scale(track_delta, 6))

        slew_accum_x = Clamp(slew_accum_x + slew_x * slew_rate / 100, -Pi/4, Pi/4)
        slew_accum_y = Clamp(slew_accum_y + slew_y * slew_rate / 100, -Pi/4, Pi/4)

        track.x = Clamp(Clamp(track.x, -Pi/4, Pi/4) + slew_accum_x, -Pi/4, Pi/4)
        track.y = Clamp(Clamp(track.y, -Pi/4, Pi/4) + slew_accum_y, -Pi/4, Pi/4)

        laser.x = track.x
        laser.y = track.y
    end

    output.setNumber(1, (laser.x * 4) / Pi)
    output.setNumber(2, (laser.y * 4) / Pi)

    output.setNumber(3, lock_point.x)
    output.setNumber(4, lock_point.y)
    output.setNumber(5, lock_point.z)

    output.setNumber(6, zoom)

    last_lock_target = lock_target
    last_slewing = slewing
    last_tracking = tracking
end

function onDraw()
    w = screen.getWidth()
    h = screen.getHeight()

    screen.setColor(0, 255, 0)

    screen.drawLine(w/2 - 6, h/2 - 4, w/2 - 6, h/2 + 4)
    screen.drawLine(w/2 + 5, h/2 - 4, w/2 + 5, h/2 + 4)

    if tracking and not slewing then
        screen.drawText(w/2 - 10, h / 2 + 10, "TRAK")
        if laser.z ~= 4000 then
            screen.drawTextBox(w/2 - 20, h / 2 + 17, 40, 5, Round(laser.z) .. "m", 0, 0)
        else
            screen.drawTextBox(w/2 - 20, h / 2 + 17, 40, 5, ">4000m", 0, 0)
        end
    end
end