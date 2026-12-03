`timescale 1ns/1ps

module tb_i_tlc;
    reg clk = 0;
    reg rst = 0;
    reg C = 0, TS = 0, TL = 0;
    wire MG, MY, MR, SG, SY, SR, ST;
    wire [5:0] lamps = {MG, MY, MR, SG, SY, SR};
    integer origin, inputs, destination;
    integer checks = 0;

    i_tlc dut (.clk(clk), .rst(rst), .C(C), .TS(TS), .TL(TL),
        .MG(MG), .MY(MY), .MR(MR), .SG(SG), .SY(SY), .SR(SR), .ST(ST));
    always #5 clk = ~clk;

    function automatic [5:0] expected_lamps(input integer phase);
        case (phase)
            0: expected_lamps = 6'b100001;
            1: expected_lamps = 6'b010001;
            2: expected_lamps = 6'b001100;
            3: expected_lamps = 6'b001010;
            default: expected_lamps = 6'bxxxxxx;
        endcase
    endfunction

    // Truth table indexed by phase and {C, TS, TL}.
    function automatic integer expected_phase(input integer phase, input reg [2:0] bits);
        reg [7:0] advance;
        case (phase)
            0: advance = 8'b10100000;
            1: advance = 8'b11001100;
            2: advance = 8'b10101111;
            3: advance = 8'b11001100;
            default: advance = 0;
        endcase
        expected_phase = advance[bits] ? (phase + 1) % 4 : phase;
    endfunction

    task automatic check(input integer phase, input reg pulse);
        if (lamps !== expected_lamps(phase) || ST !== pulse)
            $fatal(1, "At %0t: phase %0d expected lamps %b ST=%b, got %b ST=%b",
                $time, phase, expected_lamps(phase), pulse, lamps, ST);
        if ((MG || MY) && (SG || SY))
            $fatal(1, "Conflicting green or amber indications at %0t", $time);
        checks = checks + 1;
    endtask

    task automatic reset_controller;
        @(negedge clk);
        rst = 1;
        {C, TS, TL} = 0;
        #1;
        check(0, 0);
        @(negedge clk);
        rst = 0;
    endtask

    task automatic drive(input reg [2:0] bits, input integer phase, input reg pulse);
        @(negedge clk);
        {C, TS, TL} = bits;
        @(posedge clk);
        #1;
        check(phase, pulse);
    endtask

    initial begin
        for (origin = 0; origin < 4; origin = origin + 1) begin
            for (inputs = 0; inputs < 8; inputs = inputs + 1) begin
                reset_controller();
                if (origin >= 1) drive(3'b101, 1, 1);
                if (origin >= 2) drive(3'b110, 2, 1);
                if (origin >= 3) drive(3'b000, 3, 1);
                destination = expected_phase(origin, inputs[2:0]);
                drive(inputs[2:0], destination, destination != origin);
                // Hold this phase for another clock, checking that ST clears.
                drive(destination == 2 ? 3'b100 : 3'b000, destination, 0);
            end
        end
        $display("PASS: all 32 phase/input combinations (%0d output checks)", checks);
        $finish;
    end
endmodule
