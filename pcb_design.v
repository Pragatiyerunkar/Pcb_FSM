module PCB #(
  parameter start     = 3'b000,
  parameter ready     = 3'b001,
  parameter execute   = 3'b010,
  parameter waiting   = 3'b011,
  parameter finish    = 3'b100,
  parameter terminate = 3'b101
)(
  input        clk,
  input        reset,
  input        enable,
  input        trigger,
  input        interrupt,
  input        new_task,

  output reg [2:0] current_state,
  output reg [2:0] next_state,
  output reg       invalid_state,
  output reg       recovery_state,
  output reg [1:0] invalid_count
);

//next state
always @(*) begin
  next_state = current_state;

  case (current_state)

    start:
      next_state = trigger ? ready : start;

    ready:
      next_state = trigger ? execute : ready;

    execute:
      next_state = interrupt ? waiting : finish;

    waiting:
      next_state = execute;

    finish:
      next_state = new_task ? start : terminate;

    terminate:
      next_state = terminate;

    default:
      next_state = start;

  endcase
end

//valid invalid transition checker
always @(*) begin
  invalid_state = 1'b0;

  case (current_state)

    start:
      if (next_state != start &&
          next_state != ready)
        invalid_state = 1'b1;

    ready:
      if (next_state != ready &&
          next_state != execute)
        invalid_state = 1'b1;

    execute:
      if (next_state != waiting &&
          next_state != finish)
        invalid_state = 1'b1;

    waiting:
      if (next_state != execute)
        invalid_state = 1'b1;

    finish:
      if (next_state != start &&
          next_state != terminate)
        invalid_state = 1'b1;

    terminate:
      if (next_state != terminate)
        invalid_state = 1'b1;

    default:
      invalid_state = 1'b1;

  endcase
end

//safe state recovery
always @(*) begin
  recovery_state = 1'b0;

  if (invalid_count == 2'b11) begin   // 3 invalid transitions
    next_state     = start;           // force safe state
    recovery_state = 1'b1;
  end
end

//state register
always @(posedge clk or posedge reset) begin
  if (reset)
    current_state <= start;
  else if (enable)
    current_state <= next_state;
end
  
  
//invalid trans counter
always @(posedge clk or posedge reset) begin
  if (reset)
    invalid_count <= 2'b00;
  else if (recovery_state)
    invalid_count <= 2'b00;            // reset after recovery
  else if (enable && invalid_state)
    invalid_count <= invalid_count + 1'b1;
end

endmodule

