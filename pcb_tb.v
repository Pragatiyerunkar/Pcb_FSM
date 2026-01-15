`timescale 1ns/1ps

module tb_PCB;

  // DUT inputs
  reg clk;
  reg reset;
  reg enable;
  reg trigger;
  reg interrupt;
  reg new_task;

  // DUT outputs
  wire [2:0] current_state;
  wire [2:0] next_state;
  wire       invalid_state;
  wire       recovery_state;
  wire [1:0] invalid_count;

  // Instantiate DUT
  PCB dut (
    .clk(clk),
    .reset(reset),
    .enable(enable),
    .trigger(trigger),
    .interrupt(interrupt),
    .new_task(new_task),
    .current_state(current_state),
    .next_state(next_state),
    .invalid_state(invalid_state),
    .recovery_state(recovery_state),
    .invalid_count(invalid_count)
  );

  // Clock generation (10 ns period)
  always #5 clk = ~clk;

  // Stimulus
  initial begin
    // Initialize
    clk        = 0;
    reset      = 1;
    enable     = 0;
    trigger    = 0;
    interrupt  = 0;
    new_task   = 0;

    // Apply reset
    #12;
    reset  = 0;
    enable = 1;

    // ===============================
    // NORMAL VALID TRANSITIONS
    // start -> ready
    #10 trigger = 1;
    #10 trigger = 0;

    // ready -> execute
    #10 trigger = 1;
    #10 trigger = 0;

    // execute -> finish
    #10 interrupt = 0;

    // finish -> terminate
    #10 new_task = 0;

    // ===============================
    // FORCE INVALID TRANSITIONS
    // (manually corrupt current_state)
    #10;
    force dut.current_state = 3'b111;  // illegal state
    #10;
    release dut.current_state;

    #10;
    force dut.current_state = 3'b110;  // illegal state
    #10;
    release dut.current_state;

    #10;
    force dut.current_state = 3'b101;  // terminate -> invalid transition
    #10;
    release dut.current_state;

    // ===============================
    // Observe recovery to START
    #50;

    // Finish simulation
    $finish;
  end

  // Monitor
  initial begin
    $monitor(
      "T=%0t | CS=%b | NS=%b | inv=%b | inv_cnt=%d | recovery=%b",
      $time, current_state, next_state,
      invalid_state, invalid_count, recovery_state
    );
  end

endmodule
