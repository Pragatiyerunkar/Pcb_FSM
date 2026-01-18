module PCB #(
  parameter start     = 3'b000,
  parameter ready     = 3'b001,
  parameter execute   = 3'b010,
  parameter waiting   = 3'b011,
  parameter fin       = 3'b100
)(
  input        clk,
  input        reset,
  input        enable,
  input        trigger,
  input        interrupt,
  input        scheduled,
  input        exit,

  output reg [2:0] current_state,
  output reg [2:0] next_state,
  output reg is_ready,
  output reg is_running,
  output reg is_waiting,
  output reg is_finished
);

always @(posedge clk) begin
  if (reset)
    current_state <= start;
  else if (enable)
    current_state <= next_state;
  else
    current_state <= current_state;
end

always @(*) begin
  next_state = current_state;
  case (current_state)
    start:    next_state = scheduled ? ready : start;
    ready:    next_state = trigger ? execute : ready;
    execute:  next_state = exit ? fin : (interrupt ? waiting : execute);
    waiting:  next_state = execute;
    fin:      next_state = fin;
    default:  next_state = start;
  endcase
end

always @(*) begin
  is_ready    = (current_state == ready);
  is_running  = (current_state == execute);
  is_waiting  = (current_state == waiting);
  is_finished = (current_state == fin);
end

endmodule


