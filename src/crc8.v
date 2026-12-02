module crc8(clk, reset, enable, data_in, crc_out);
input clk, reset, enable, data_in;
output reg [7:0] crc_out;

wire fb;
assign fb = data_in ^ crc_out[7];

always @(posedge clk or posedge reset)
    begin
        if (reset)
            crc_out <= 8'h00;
        else if (enable)
            crc_out <= {crc_out[6:0], 1'b0} ^ (fb ? 8'h07 : 8'h00);
    end
endmodule
