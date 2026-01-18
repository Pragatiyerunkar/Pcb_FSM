module tb_PCB;

  reg clk;
  reg reset;
  reg enable;
  reg trigger;
  reg interrupt;
  reg scheduled;
  reg exit;

  wire [2:0] current_state;
  wire [2:0] next_state;
  wire is_ready;
  wire is_running;
  wire is_waiting;
  wire is_finished;

  PCB dut (
    .clk(clk),
    .reset(reset),
    .enable(enable),
    .trigger(trigger),
    .interrupt(interrupt),
    .scheduled(scheduled),
    .exit(exit),
    .current_state(current_state),
    .next_state(next_state),
    .is_ready(is_ready),
    .is_running(is_running),
    .is_waiting(is_waiting),
    .is_finished(is_finished)
  );

  always #5 clk = ~clk;

  initial begin
    clk        = 0;
    reset      = 1;
    enable     = 0;
    trigger    = 0;
    interrupt  = 0;  //  FIXED: initialized to prevent 'x'
    scheduled  = 0;
    exit       = 0;

    #12 reset = 0;
    enable    = 1;

    #10 scheduled = 1;
    #10 scheduled = 0;

    #10 trigger = 1;
    #10 trigger = 0;

    #10 interrupt = 1;
    #10 interrupt = 0;

    #20;

    #10 exit = 1;
    #10 exit = 0;

    #30;
    $finish;
  end

  initial begin
    $monitor(
      "T=%0t | CS=%b | NS=%b | ready=%b run=%b wait=%b fin=%b",
      $time, current_state, next_state,
      is_ready, is_running, is_waiting, is_finished
    );
  end

   initial begin
    $dumpfile("tb_PCB.vcd");
    $dumpvars(0, tb_PCB);
  end

endmodule
