// One expression that takes 20000 calls, and 20000 references to its value.
local slow = std.foldl(function(total, each) total + each, std.range(1, 20000), 0);
std.foldl(function(total, index) total + slow, std.range(1, 20000), 0)
