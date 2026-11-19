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

--- @function Converts physics sensor rotation outputs to a rotation matrix for use in other functions
--- @param rx number The x rotation in radians.
--- @param ry number The y rotation in radians.
--- @param rz number The z rotation in radians.
function IJK(rx,ry,rz)local cx,cy,cz=Cos(rx),Cos(ry),Cos(rz)local sx,sy,sz=Sin(rx),Sin(ry),Sin(rz) return Vec(Vec(cy*cz,cy*sz,-sy),Vec(-cx*sz+sx*sy*cz,cx*cz+sx*sy*sz,sx*cy),Vec(cx*sy*cz+sx*sz,cx*sy*sz-sx*cz,cx*cy))end

-- Projects vectors from global to local space and vice versa
function Global(A,ijk)return Add(Scale(ijk.x, A.x),Add(Scale(ijk.y, A.y),Scale(ijk.z, A.z)))end

-- Projects vectors from cartesian to spherical coordinates and vice versa
function Cartesian(A)local horizontal = Cos(A.y) * A.z return Vec(Sin(A.x) * horizontal, Sin(A.y) * A.z, Cos(A.x) * horizontal)end

self = {}
function onTick()

    self.GPS = Vec(input.getNumber(4), input.getNumber(8), input.getNumber(12))
    self.IJK = IJK(input.getNumber(16), input.getNumber(20), input.getNumber(24))

    for i = 1, 8 do
        if (input.getBool((i*4)-3)) then
            distance = input.getNumber((i*4)-3)
            radarX = input.getNumber((i*4)-2) * Tau
            radarY = input.getNumber((i*4)-1) * Tau

            target_gps = Add(Global(Cartesian(Vec(radarX, radarY, distance)), self.IJK), self.GPS)

            output.setBool(i, true)
            output.setNumber((i*3)-2, target_gps.x)
            output.setNumber((i*3)-1, target_gps.y)
            output.setNumber((i*3), target_gps.z)
        else
            output.setBool(i, false)
            output.setNumber((i*3)-2, 0)
            output.setNumber((i*3)-1, 0)
            output.setNumber((i*3), 0)
        end
    end
end