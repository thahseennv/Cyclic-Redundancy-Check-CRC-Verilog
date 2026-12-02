module crc8_tb;
reg clk, reset, enable, data_in;
wire [7:0] crc_out;

crc8 U1(clk, reset, enable, data_in, crc_out);

initial clk = 0;
always #5 clk = ~clk;

task send_byte;
input [7:0] b;
integer i;
begin
    for (i = 7; i >= 0; i = i - 1)
        begin
            data_in = b[i];
            @(negedge clk);
        end
end
endtask

task do_reset;
begin
    reset = 1;
    @(negedge clk);
    reset = 0;
end
endtask

task check;
input [7:0] expected;
begin
    if (crc_out === expected)
        $display("PASS: crc_out = %h", crc_out);
    else
        $display("FAIL: crc_out = %h, expected %h", crc_out, expected);
end
endtask

initial
    begin
        $dumpfile("wave.vcd");
        $dumpvars(0, crc8_tb);

        enable = 1; data_in = 0; reset = 1;
        @(negedge clk);
        @(negedge clk);
        reset = 0;

        // Test 1: CRC of 01 (expect 07)
        send_byte(8'h01);
        check(8'h07);

        // Test 2: checker, send the CRC right after the message (expect 00)
        send_byte(8'h07);
        check(8'h00);

        // Test 3: "123456789" (expect F4)
        do_reset;
        send_byte(8'h31); send_byte(8'h32); send_byte(8'h33);
        send_byte(8'h34); send_byte(8'h35); send_byte(8'h36);
        send_byte(8'h37); send_byte(8'h38); send_byte(8'h39);
        check(8'hF4);

        // Test 4: wrong CRC (expect non-zero)
        do_reset;
        send_byte(8'h01);
        send_byte(8'h06);
        if (crc_out !== 8'h00)
            $display("PASS: error detected, crc_out = %h", crc_out);
        else
            $display("FAIL: error not detected");

        $finish;
    end
endmodule
