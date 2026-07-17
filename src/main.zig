const std = @import("std");
const Io = std.Io;
const rl = @import("raylib");
const print = std.debug.print;

const zig_maze_generator = @import("zig_maze_generator");

// Grid
const GRID_W: i32 = 20;
const GRID_H: i32 = 20;

// Raylib
const WIN_W: i32 = 600;
const WIN_H: i32 = 600;
const CELL_W: i32 = WIN_W / GRID_W;
const CELL_H: i32 = WIN_H / GRID_H;
const WALL_W: i32 = 2;

const Cell = struct {
    id: u32 = 0,
    visited: bool = false,
    walls: Walls,
};

const Walls = struct {
    top: bool = true,
    bottom: bool = true,
    left: bool = true,
    right: bool = true
};

// https://en.wikipedia.org/wiki/Maze_generation_algorithm#Aldous-Broder_algorithm
// 1. Pick a random cell as the current cell and mark it as visited.
// 2. While there are unvisited cells:
    // 2.1. Pick a random neighbour.
    // 2.2. If the chosen neighbour has not been visited:
        // 2.2.1. Remove the wall between the current cell and the chosen neighbour.
        // 2.2.2. Mark the chosen neighbour as visited.
    // 2.3. Make the chosen neighbour the current cell.

fn getValidNeighbors(x: usize, y: usize, alloc: std.mem.Allocator) ![]u8 {
    var list = try std.ArrayList(u8).initCapacity(alloc, 0);
    defer list.deinit(alloc);

    // 1 = top, 2 = bottom, 3 = left, 4 = right
    if (y > 0)          try list.append(alloc, 1); // Check top
    if (y < GRID_H - 1) try list.append(alloc, 2); // Check bottom
    if (x > 0)          try list.append(alloc, 3); // Check left
    if (x < GRID_W - 1) try list.append(alloc, 4); // Check right

    return try list.toOwnedSlice(alloc);
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const alloc = init.gpa;

    // Random
    const seed: u64 = @intCast(std.Io.Clock.real.now(io).toMicroseconds());
    var prng = std.Random.DefaultPrng.init(seed);
    const random = prng.random();

    var grid: [GRID_H][GRID_W]Cell = undefined;
    var visitedCells: i32 = 0;
    for (&grid) |*row| {
        for (row) |*cell| {
            cell.* = Cell{
                .walls = Walls{}
            };
        }
    }

    var coordX: usize = 0;
    var coordY: usize = 0;
    var cellId: u32 = 1;
    var currentCell = &grid[coordY][coordX];

    currentCell.visited = true;
    currentCell.id = cellId; 
    visitedCells += 1;
    cellId += 1;

    while (visitedCells != (GRID_W * GRID_H)) {
        // Pick a random neighbor
        const validNeighbors = try getValidNeighbors(coordX, coordY, alloc);
        defer alloc.free(validNeighbors);
        const pick = validNeighbors[random.uintAtMost(usize, validNeighbors.len - 1)];

        if (pick == 1) coordY -= 1
        else if (pick == 2) coordY += 1
        else if (pick == 3) coordX -= 1
        else if (pick == 4) coordX += 1;
        
        var neighborCell = &grid[coordY][coordX];
        
        if (!neighborCell.visited) {
            if (pick == 1) {
                neighborCell.walls.bottom = false;
            } else if (pick == 2) {
                currentCell.walls.bottom = false;
            } else if (pick == 3) {
                neighborCell.walls.right = false;
            } else if (pick == 4) {
                currentCell.walls.right = false;
            }

            neighborCell.visited = true;
            neighborCell.id = cellId;
            visitedCells += 1;
            cellId += 1;
        }

        currentCell = neighborCell;
    }

    try renderMazeInTerminal(grid);
    try renderMazeInRaylib(grid);
}

fn renderMazeInRaylib(grid: [GRID_H][GRID_W]Cell) !void {
    rl.initWindow(WIN_W, WIN_H, "zig maze generator");
    defer rl.closeWindow();

    // TODO
    // var currentId: usize = 0;

    rl.setTargetFPS(60);

    while(!rl.windowShouldClose()) {
        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(rl.Color.white);

        var cell = grid[0][0];
        for (0..GRID_H) |row| {
            for (0..GRID_W) |col| {
                // currentId += 1;
                cell = grid[row][col];
                if (cell.walls.bottom) {
                    rl.drawRectangleRec(
                        rl.Rectangle.init(
                            @as(f32, @floatFromInt(col)) * CELL_W,
                            @as(f32, @floatFromInt(row)) * CELL_H + CELL_H - WALL_W,
                            CELL_W,
                            WALL_W,
                        ),
                        rl.Color.black
                    );
                }
                if (cell.walls.right) {
                    rl.drawRectangleRec(
                        rl.Rectangle.init(
                            @as(f32, @floatFromInt(col)) * CELL_W + CELL_W - WALL_W,
                            @as(f32, @floatFromInt(row)) * CELL_H,
                            WALL_W,
                            CELL_H,
                        ),
                        rl.Color.black
                    );
                }
            }
        }
    }
}

fn renderMazeInTerminal(grid: [GRID_H][GRID_W]Cell) !void {
    var cell = grid[0][0];
    for (0..GRID_W) |_| {
        print("+---", .{});
    }
    print("+", .{});
    for (0..GRID_H) |row| {
        for (0..2) |step| {
            print("\n", .{});
            for (0..GRID_W) |col| {
                cell = grid[row][col];
                if (step == 0) {
                    if (col == 0) print("|", .{});
                    if (cell.walls.right) {
                        print("   |", .{});
                    }
                    else {
                        print("    ", .{});
                    }
                }
                else if (step == 1) {
                    if (col == 0) print("+", .{});
                    if (cell.walls.bottom) {
                        print("---+", .{});
                    }
                    else {
                        print("   +", .{});
                    }
                }
            }
        }
    }
}
