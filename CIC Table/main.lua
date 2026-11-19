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


view = "self"

smooth_view_x = 0
smooth_view_y = 0

arrow = {
    {-3, -3},
    {3, -3},
    {0, 6}
}

pan_speed = 0

view_x = 0
view_y = 0

zoom = 5
smooth_zoom = 5

function onTick()
    self = {}
    self.x = input.getNumber(3)
    self.z = input.getNumber(5)

    if input.getBool(11) == true then
        view = "self"
        view_x = input.getNumber(3)
        view_y = input.getNumber(5)
        zoom = 3
    end

    if input.getBool(13) == true then
        view = "gps"
        view_x = input.getNumber(1)
        view_y = input.getNumber(2)
    end

    if view == "self" then
        view_x = input.getNumber(3)
        view_y = input.getNumber(5)
    end

	pan_speed = 2 * zoom


    if input.getBool(1) or input.getBool(2) or input.getBool(3) or input.getBool(4) then
        view = "gps"

        if input.getBool(1) then view_y = view_y + pan_speed end
        if input.getBool(2) then view_y = view_y - pan_speed end
        if input.getBool(3) then view_x = view_x - pan_speed end
        if input.getBool(4) then view_x = view_x + pan_speed end
    end

    static_radar = input.getBool(5)
    aesa_radar = input.getBool(6)

    if input.getBool(9) then zoom = Clamp(zoom - 0.1, 1, 40) end
    if input.getBool(10) then zoom = Clamp(zoom + 0.1, 1, 40) end

    smooth_view_x = smooth_view_x * 0.95 + view_x * 0.05
    smooth_view_y = smooth_view_y * 0.95 + view_y * 0.05
    smooth_zoom = smooth_zoom * 0.95 + zoom * 0.05

    angle = input.getNumber(6) * Tau

    output.setNumber(1, view_x)
    output.setNumber(3, view_y)
    output.setNumber(4, smooth_view_x)
    output.setNumber(5, smooth_view_y)
    output.setNumber(6, smooth_zoom)
end

function onDraw()
    w = screen.getWidth()
    h = screen.getHeight()
    hw = w/2
    hh = h/2

    screen.setMapColorSnow(15,15,15)
    screen.setMapColorSand(13,13,13)
    screen.setMapColorGrass(11,11,11)
    screen.setMapColorGravel(9,9,9)
    screen.setMapColorLand(7,7,7)
    screen.setMapColorRock(5,5,5)
    screen.setMapColorShallows(3,3,3)
    screen.setMapColorOcean(1,1,1)
    screen.drawMap(smooth_view_x, smooth_view_y, smooth_zoom)

    ship_x, ship_y = map.mapToScreen(smooth_view_x, smooth_view_y, smooth_zoom, w, h, self.x, self.z)

    rotated_arrow = {}

    for i = 1, #arrow do
        rotated_arrow[i] = {
          arrow[i][1] * math.cos(angle) - arrow[i][2] * math.sin(angle),
          arrow[i][1] * math.sin(angle) + arrow[i][2] * math.cos(angle)
        }
    end

    screen.setColor(255,255,255)
    screen.drawTriangleF(ship_x+rotated_arrow[1][1], ship_y-rotated_arrow[1][2], ship_x+rotated_arrow[2][1], ship_y-rotated_arrow[2][2], ship_x+rotated_arrow[3][1], ship_y-rotated_arrow[3][2])


    if view == "gps" then
        screen.setColor(255,255,255,25)
        screen.drawLine(0, hh, w, hh)
        screen.drawLine(hw, h, hw, 0)
    end

    if static_radar then
        local edge_x, edge_y = map.mapToScreen(smooth_view_x, smooth_view_y, smooth_zoom, w, h, self.x + 3200, self.z)

        local radius_px = math.sqrt((edge_x - ship_x)^2 + (edge_y - ship_y)^2)

        screen.setColor(0, 255, 0, 2)
        screen.drawCircleF(ship_x, ship_y, radius_px)
        screen.setColor(0, 255, 0, 10)
        screen.drawCircle(ship_x, ship_y, radius_px)
    end

    if aesa_radar then
        local edge_x, edge_y = map.mapToScreen(smooth_view_x, smooth_view_y, smooth_zoom, w, h, self.x + 10000, self.z)

        local radius_px = math.sqrt((edge_x - ship_x)^2 + (edge_y - ship_y)^2)

        screen.setColor(0, 255, 0, 2)
        screen.drawCircleF(ship_x, ship_y, radius_px)
        screen.setColor(0, 255, 0, 10)
        screen.drawCircle(ship_x, ship_y, radius_px)        
    end
end