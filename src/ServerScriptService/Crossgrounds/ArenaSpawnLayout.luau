-- Reviewed circulation envelopes, in template coordinates. Not the scenery's bounding box.
local Layout={Version=1}
local function rect(x1,z1,x2,z2) return {{x1,z1},{x2,z1},{x2,z2},{x1,z2}} end
Layout.Maps={
 shipment={polygons={rect(1740,286,1861,396)},floors={80},anchor={1795.0120849609375,83.5999984741211,341.88818359375},limit=40,step=8},
 courtyard={polygons={{{1745,116},{1890,129},{1855,564},{1710,551}}},floors={81},anchor={1820,84.5999984741211,308.333251953125},limit=56,step=12},
 house={polygons={rect(1788,314,1877,381)},floors={85.5},anchor={1839.8243408203125,89.07891845703125,360.463623046875},limit=32,step=7},
 factory={polygons={rect(1749.5,251,1840.5,315)},floors={80},anchor={1793,83.69999694824219,274},limit=32,step=8},
 assault={polygons={rect(1753,175,1967,470)},floors={80,82.6},anchor={1840,84.5999984741211,335},limit=64,step=12},
 beach={polygons={rect(1702,360,1880,480)},floors={-149.27},anchor={1785,-145.6739044189453,405},limit=48,step=10},
 crossroads={polygons={rect(1610,150,1982,528)},floors={80.4,86.4},anchor={1789.3333740234375,83.99872589111328,342.666748046875},limit=64,step=14},
 dust={polygons={{{1640,185},{1950,185},{1950,452},{1900,480},{1640,480},{1625,355}}},floors={80},anchor={1741.241943359375,83.5999984741211,303.431396484375},limit=64,step=12},
 sandtown={polygons={rect(1695,202,1900,428)},floors={80,84},anchor={1780.6556396484375,83.5999984741211,290.7646484375},limit=56,step=10},
 trey_arching={polygons={rect(1633,240,1967,444)},floors={80,86},anchor={1790.719970703125,83.5999984741211,351.68017578125},limit=56,step=12},
 neighborhood={polygons={rect(1610,178,2037,489)},floors={70.4,74,80,87},anchor={1736.2105712890625,83.5999984741211,324.05078125},limit=64,step=12},
 -- Both levels connect through the existing ladders after correcting the ice caps' box collision.
 glacier={polygons={{{1730,336},{1784,280},{1902,280},{1902,431},{1860,461},{1730,461}}},floors={-167.5,-142.5},anchor={1738,-163.9,375},limit=48,step=10},
 nuketown={polygons={{{1660,267},{1830,180},{1950,230},{1875,335},{1870,451},{1805,515},{1660,515}}},floors={74.5,80,86,92.5},anchor={1757.806884765625,86.39595794677734,405.430908203125},limit=64,step=12},
 arena={polygons={rect(1755,275,1845,405)},floors={80},anchor={1802,83.5999984741211,323.60009765625},limit=40,step=8},
 -- The former Y=83 markers were on the invisible CLIP ceiling. Play is below it.
 matrix={polygons={rect(1740,277,1885,422),rect(1740,247,1790,365)},floors={-20.8,-5.8,18.2,27.2,45.2},anchor={1812,-17.2,349.25},limit=48,step=9},
}
local function inside(p,polygon)
 local yes=false local j=#polygon
 for i,a in polygon do
  local b=polygon[j]
  if (a[2]>p.Z)~=(b[2]>p.Z) and p.X<(b[1]-a[1])*(p.Z-a[2])/(b[2]-a[2])+a[1] then yes=not yes end
  j=i
 end
 return yes
end
function Layout.Contains(id,cf)
 local map=Layout.Maps[id] if not map then return false end
 local height=false for _,floor in map.floors do if math.abs(cf.Y-(floor+3.6))<=5 then height=true break end end
 if not height then return false end
 for _,polygon in map.polygons do if inside(cf.Position,polygon) then return true end end
 return false
end
return Layout
