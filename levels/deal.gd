extends RefCounted
## The seed. One number deals a whole month: the three played days and the last day.
## Nothing here reads the map. The lists below are what the map allows, and the level checks
## prove them against the map every time they run (the checks "leaders", "sleeps" and "seeds").

const M := preload("res://levels/metrics.gd")

## For each played day, the posts where that day's leader may stand (the tag of a "leader" row).
## A post is legal when nothing in reach is high enough for one jump to put that leader on its
## back, and when no open sleeping place is a doorstep from it.
const POSTS := [["arcade", "quay"], ["arcade", "quay", "slip"], ["arcade", "quay", "slip"]]
