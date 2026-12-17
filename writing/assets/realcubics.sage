import matplotlib.pyplot as plt
import math

points = []
pts = []
annotations = []
selected_point = None
types = []
fig, ax = plt.subplots()

def bring_it_on():
    pts = []
    fig.canvas.mpl_connect('button_press_event', on_press)
    fig.canvas.mpl_connect('motion_notify_event', on_motion)
    fig.canvas.mpl_connect('button_release_event', on_release)
    set_axes()
    plt.show()

def set_axes():
    ax.set_xlim(-10, 10)
    ax.set_ylim(-10, 10)
    ax.set_aspect('equal')
    
    ax.set_xlabel("x")
    ax.set_ylabel("y")
    ax.set_title("Click to add to 6 points; drag points to move them")
    ax.grid(True)

# Add a point
def add_point(x, y):
    
    p, = ax.plot(x, y, 'o', markersize=8,
                 picker=8, color='green')

    pts.append(p)

    fig.canvas.draw_idle()

# Mouse button pressed
def on_press(event):
    global selected_point

    if event.inaxes != ax:
        return

    # Check whether an existing point was selected
    for i, p in enumerate(pts):
        contains, _ = p.contains(event)

        if contains:
            selected_point = i
            return

        # Otherwise create a new point
    if len(pts) >= 6:
        draw_with_types()
    else:
        add_point(event.xdata, event.ydata)

# Mouse moved
def on_motion(event):
    if selected_point is None:
        return

    if event.inaxes != ax:
        return

    x, y = event.xdata, event.ydata

    p = pts[selected_point]
    p.set_data([x], [y])

    fig.canvas.draw_idle()


# Mouse button released
def on_release(event):
    global selected_point
    selected_point = None
    if len(pts) >= 6:
        draw_with_types()

colors = {-1:'red',1:'blue'}
var('x','y')
def draw_with_types():
      global pts
      points = [(p.get_xdata()[0], p.get_ydata()[0]) for p in pts]
      plt.cla()
      set_axes()
      types = []
      for i in range(0,6):
          cwt = conic_with_type(points, i)
          f = (matrix([x,y,1])*cwt['conic']*matrix([x,y,1]).transpose()).trace()
          p = implicit_plot(f, (x,-10,10), (y,-10,10), linestyle='dotted', color=colors[cwt['type']])
          types.append(cwt['type'])
          print(f"Conic {i}: {cwt['type']}")
          p.matplotlib(figure=fig, sub=ax)
                                
      for i in range(0,6):
            for j in range(0,i):
                  lwt = line_with_type(points,i,j)
                  f = vector([x,y,1]).dot_product(vector(lwt['line']))
                  p = implicit_plot(f, (x,-10,10), (y,-10,10), linestyle='dashed', color=colors[lwt['type']])
                  print(f"Line {i},{j}: {lwt['type']}")
                  types.append(lwt['type'])
                  p.matplotlib(figure=fig, sub=ax)
      pts = []            
      for i in range(0,6):
            type_of_line = exceptional_type(points,i)
            print(f"Exc {i}: {type_of_line}")
            types.append(type_of_line)
            p, = ax.plot(points[i][0], points[i][1], 'o', color=colors[type_of_line], markersize=8, picker=8)
            pts.append(p)
            
      print(f"Hyperbolic: {len([x for x in types if x == -1])}; Elliptic = {len([x for x in types if x == 1])}") 
      fig.canvas.draw_idle()

def line_through(two_points):
    M = matrix([[two_points[0][0], two_points[0][1], 1],
                [two_points[1][0], two_points[1][1], 1]])
    return M.right_kernel().basis()[0]

def conic_through(five_points):
    M = matrix(RR, [
        [x^2, x*y, y^2, x, y, 1]
        for x, y in five_points 
    ])
    A,B,C,D,E,F = M.right_kernel().basis()[0] 
    Q = matrix(RR, [[A,   B/2, D/2],
                    [B/2, C,   E/2],
                    [D/2, E/2, F]])
    return Q

def polar(Q, point):
    return Q*vector([point[0],point[1],1])

def definite_conic_line(Q, line):
    v1, v2 = matrix(line).right_kernel().basis()
    b = (matrix(v1)*Q*matrix(v2).transpose()).trace()
    a = (matrix(v1)*Q*matrix(v1).transpose()).trace()
    c = (matrix(v2)*Q*matrix(v2).transpose()).trace()
    return (b^2-a*c).sign()

def conic_with_type(points,i):
    Q = conic_through([points[j] for j in range(0,6) if j != i])
    line = polar(Q,points[i])
    return {'conic': Q, 'type':definite_conic_line(Q, line)}

def exceptional_type(points,i):
    A,B,C,D,E = [points[j] for j in range(0,6) if j != i]
    X = points[i]
    XA = line_through([X,A])
    Q1 = conic_through([X,B,C,D,E])
    TQ1 = vector(matrix(X+(1,))*Q1)

    XB = line_through([X,B])
    XBinf = vector((XB[1],-XB[0], 0)) # Intersection with the line at infinity
    Q2 = conic_through([X,A,C,D,E])
    TQ2 = matrix(X+(1,))*Q2
    TQ2inf = vector((TQ2[0,1],-TQ2[0,0],0)) # Intersection with the line at infinity
    return XA.inner_product(XBinf).sign() * XA.inner_product(TQ2inf).sign() * TQ1.inner_product(XBinf).sign() * TQ1.inner_product(TQ2inf).sign()

def line_with_type(points,i,j):
    A,B,C,D = [points[k] for k in range(0,6) if k != i and k != j]
    AB = line_through([A,B])
    CD = line_through([C,D])

    line = line_through([points[i],points[j]])
    AD = line_through([A,D])
    BC = line_through([B,C])
    ADL = matrix([line, AD]).right_kernel().basis()[0]
    BCL = matrix([line, BC]).right_kernel().basis()[0]

    return {'line':line, 'type':AB.inner_product(ADL).sign()*AB.inner_product(BCL).sign()*CD.inner_product(ADL).sign()*CD.inner_product(BCL).sign()}

bring_it_on()
