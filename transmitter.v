// Transmitter
// Transform 8-bit parallel data input to serial output

////////////////////////////////
// transmitter
////////////////////////////////
module transmitter (

);

    transmitter_datapath    u1
    transmitter_controller  u2 

endmodule

////////////////////////////////
// transmitter_datapath
////////////////////////////////
module transmitter_datapath (
    input [7:0]     data_in,
    input           clk,
    input           stopBit,
    output reg      tx,
);
    reg [7:0] data;

    always @ (posedge clk) begin

    end

endmodule

////////////////////////////////
// controller unit
////////////////////////////////
module transmitter_controller (
    input           tx_en,
    input           clk,
    input           clk_en,
    output wire     stopBit,
    output wire     tx_busy
);
    parameter TX_STATE_IDLE     = 2'b00;
    parameter TX_STATE_START    = 2'b01;
    parameter TX_STATE_DATA     = 2'b10;
    parameter TX_STATE_STOP     = 2'b11;

    reg [1:0]       q, q_next;
    reg [2:0]       bit_pos;            

    //present state logic
    always @ (posedge clk) begin
        if (!clk_en) begin
            q <= 0;
        end
        else begin
            q <= q_next;
        end
    end

    //next state logic
    always @ (*) begin
        case (q)
            TX_STATE_IDLE   : begin
                                if (tx_en) 
                                    begin 
                                        q_next = TX_STATE_START;
                                    end
                                else
                                    begin
                                        q_next = TX_STATE_IDLE;
                                    end
                              end
            TX_STATE_START  : begin q_next = TX_STATE_DATA; end
            TX_STATE_DATA   : begin
                                if (bit_pos <= 7) 
                                    begin 
                                        q_next = TX_STATE_DATA;
                                    end
                                else
                                    begin
                                        q_next = TX_STATE_STOP;
                                    end
                              end
            TX_STATE_STOP   : begin q_next = TX_STATE_IDLE; end
        endcase
    end

    //counter
    always @ (posedge clk) begin
        if (clk_en && q==TX_STATE_DATA) begin
            bit_pos <= bit_pos + 1;
        end
        else begin
            bit_pos <= 0;
        end
    end

    //output logic
    assign tx_busy = (q != TX_STATE_IDLE);

endmodule