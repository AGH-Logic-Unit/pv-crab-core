module mul (
  input logic clk_i,
  input logic rst_ni,

  input logic flush_i,
  input logic disp_valid_i,
  input logic wb_ready_i,

  input logic [63:0] operand_a_i,
  input logic [63:0] operand_b_i,
  input logic [ 2:0] operator_i,

  input t__exe_headers disp_headers_i,


  output logic disp_ready_o,
  output logic wb_valid_o,

  output logic [63:0] wb_result_o,
  output t__exe_headers wb_headers_o
);
  import mul_pkg::*;

  logic [64:0] operand_a_reg, operand_b_reg, operand_a_reg_2, operand_b_reg_2;
  logic [2:0] operator_reg, operator_reg2, operator_reg3;
  logic [129:0] result, result_reg;
  logic valid_reg, valid_reg_2, stall_3, stall_2;




  //EX1

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      operand_a_reg <= '0;
      operand_b_reg <= '0;
      operator_reg  <= '0;
      valid_reg     <= 0;
    end else
    if (stall_2) begin

    end else begin
      valid_reg    <= disp_valid_i;
      operator_reg <= operator_i;
      case (operator_i)
        MULH: begin
          operand_a_reg <= {operand_a_i[63], operand_a_i};
          operand_b_reg <= {operand_b_i[63], operand_b_i};
        end
        MULHSU: begin
          operand_a_reg <= {operand_a_i[63], operand_a_i};
          operand_b_reg <= {1'b0, operand_b_i};
        end
        default: begin
          operand_a_reg <= {1'b0, operand_a_i};
          operand_b_reg <= {1'b0, operand_b_i};
        end
      endcase
    end
  end



  //EX2

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      valid_reg_2     <= 0;
      operand_a_reg_2 <= '0;
      operand_b_reg_2 <= '0;
      operator_reg2   <= '0;
    end else
    if (stall_3) begin

    end else begin
      operand_a_reg_2 <= operand_a_reg;
      operand_b_reg_2 <= operand_b_reg;
      operator_reg2   <= operator_reg;
      valid_reg_2     <= valid_reg;
    end
  end

  always_comb begin
    result = operand_a_reg_2 * operand_b_reg_2;
  end

  //EX3

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      result_reg    <= 0;
      wb_valid_o    <= 0;
      wb_valid_o    <= 0;
      operator_reg3 <= 0;
    end else
    if (stall_3) begin

    end else begin
      operator_reg3 <= operator_reg2;
      wb_valid_o    <= valid_reg_2;
      result_reg    <= result;
    end
  end

  always_comb begin
    disp_ready_o = !stall_2;
    stall_3      = wb_valid_o && !wb_ready_i;
    stall_2      = stall_3;
    unique case (operator_reg3)
      MUL: begin
        wb_result_o = result_reg[63:0];
      end
      MULW: begin
        wb_result_o[31:0]  = result_reg[31:0];
        wb_result_o[63:32] = {32{result_reg[31]}};
      end
      default: begin
        wb_result_o = result_reg[127:64];
      end
    endcase
  end

endmodule
