# moves_extra.py: the bow in the left hand, upright beside him; it leans when he walks and runs. Drawing the bow is done in the game (scripts/bowman.gd)
def hold_left(how,s=0,br=0):
    if how=='stand':P.grip('Left',(.262,-.130,.575),(.12,-.22,1),(-1,0,0),(.4,1,-.1))
    elif how=='walk':P.grip('Left',(.292,-.115+.045*s,.605),(.20,-.50,.90),(-1,0,0),(.4,1,-.1))
    else:P.grip('Left',(.30,-.10+.09*s,.66),(.22,-.95,.42),(-1,0,0),(.5,1,-.1))
