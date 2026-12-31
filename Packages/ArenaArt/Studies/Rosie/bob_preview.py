"""Fire Bob and Rosie. Start at full size
and ease in for the high toss."""
from idle_preview import turn, np, sys, \
   get_context

def ease(x):
    x=min(1,max(0,x))
    return x*x*(3-2*x)

def frame(n):
    i=2*n
    zoom=ease((i-96)/100)*(1-ease((i-424)/100))
    center=[.97*zoom,-.5*zoom,2.1+.78*zoom]
    return turn.render(i,-23,4,960,shot=( \
      center,5.12-3.02*zoom))

if __name__=='__main__':
    with get_context('fork').Pool(4) as pool:
        for image in pool.imap(frame,range( \
          264)):
            sys.stdout.buffer.write(image.tobytes())
