const std = @import("std");
const Io = std.Io;
const rl = @import("raylib");
const print = std.debug.print;

const zig_maze_generator = @import("zig_maze_generator");

// Main
const WIN_W: i32 = 600;
const WIN_H: i32 = 600;
const TITLE = "zig maze generator";
const FPS = 60;

// Cell
const CELL_SIZE = rl.Vector2.init(30, 30);
const PATH_COLOR = rl.Color.init(255, 255, 255, 255);
const WALL_COLOR = rl.Color.init(0, 0, 0, 255);
const CURRENT_CELL = rl.Color.init(255, 0, 0, 255);

// Grid
// TODO
// const GRID_W = WIN_W / CELL_SIZE.x;
// const GRID_H = WIN_H / CELL_SIZE.y;
const GRID_W: i32 = 20;
const GRID_H: i32 = 20;

const Cell = struct {
    visited: bool = false,
};

// https://en.wikipedia.org/wiki/Maze_generation_algorithm#Aldous-Broder_algorithm
// 1. Pick a random cell as the current cell and mark it as visited.
// 2. While there are unvisited cells:
    // 2.1. Pick a random neighbour.
    // 2.2. If the chosen neighbour has not been visited:
        // 2.2.1. Remove the wall between the current cell and the chosen neighbour.
        // 2.2.2. Mark the chosen neighbour as visited.
    // 2.3. Make the chosen neighbour the current cell.

pub fn main() !void {
    // Random
    // var prng = std.Random.DefaultPrng.init(@as(u64, 1234)); // not random ):
    // const random = prng.random();

    const grid:[GRID_H][GRID_W]Cell = undefined;
    var visitedCells = 0;

    const currentCell = grid[0][0];
    currentCell.visited = true;
    visitedCells += 1;
}
