
module cpu import cpu_pkg::*; #(
    parameter EH_ADDR = 32'h280 //exception handler addr
)(
    output logic halt,
    input logic  clk,
    input logic  rst_
);

    logic                   exception; 
    logic [BW-1:0]          pc_addr;
    logic [BW-1:0]          imem_rdata;
    logic [BW-1:0]          r1_data;
    logic [BW-1:0]          r2_data;
    logic [RF_ADDR_MSB:0]   r1_addr;    //regfile addr
    logic [RF_ADDR_MSB:0]   r2_addr;    //regfile addr
    logic [RF_ADDR_MSB:0]   rf_waddr;
    logic [BW-1:0]          rf_wdata_s5;
    logic                   rf_wren_;
    logic [BW-1:0]          alu_in_1;
    logic [BW-1:0]          alu_in_2;
    logic [ALU_OP_BW-1:0]   alu_op;
    logic [BW-1:0]          alu_out;
    logic [SHAMT_BW-1:0]    shamt;  //shift amount
    logic [IMM_BW-1:0]      imm;
    logic [BW-1:0]          signed_imm;         //imm that may or may not be sign extended depending on ctrl sigs
    logic                   sign_ext_imm_en;    //en for sign ext of signed_imm
    logic                   use_imm;            //use imm for input of alu
    logic [BW-1:0]          dmem_rdata;
    logic                   dmem_wren_;
    logic                   wb_sel_mem;
    logic [JMP_MSB:0]       jmp_addr;     //jmp addr for pc, used in j, jal, not jr
    logic [3:0]             byte_en;      //byte_en, shared accross regfile and dmem
    logic                   load_link_;   //high on ll
    logic                   check_link;   //high on sc
    logic                   atomic;       //high for ll and sc
    logic                   equal;        // values were equal for branches
    logic                   breq;         // doing a branch on equal
    logic                   not_equal;    // values were not equal for branches
    logic                   brne;         // doing a branch on not equal
    logic                   jmp;          //indicates j or jal instr
    logic                   jal;          //indicates jal instr
    logic                   jreg;         //indicates jr instr
    logic                   mfc0_en;      //move to and from crypt regs
    logic                   mtc0_en;      //move to and from crypt regs
    logic                   stall_pipe;

    //ll and sc stuff
    logic [BW-1:0] link_addr, next_link_addr;
    logic link_valid, next_link_valid, link_addr_match;
    logic link_wren_;
    logic use_mem_wren_;

    //pipeline ctrl sigs
    logic halt_s2;

    logic atomic_s3;
    logic wb_sel_mem_s3;
    logic check_link_s3;
    logic dmem_wren_s3_;
    logic rf_wren_s3_;
    logic [RF_ADDR_MSB:0] rf_waddr_s3;
    logic load_link_s3_;
    logic [BW-1:0] r2_data_s3;
    logic [BW-1:0] r1_data_s3;
    logic use_imm_s3;
    logic [BW-1:0] signed_imm_s3;
    logic [SHAMT_BW-1:0] shamt_s3;
    logic [ALU_OP_BW-1:0] alu_op_s3;
    logic [3:0] byte_en_s3;
    logic halt_s3;
    logic signed_imm_en_s3;
    logic mtc0_en_s3;

    logic [BW-1:0] alu_out_s4;
    logic atomic_s4;
    logic wb_sel_mem_s4;
    logic check_link_s4;
    logic dmem_wren_s4_;
    logic rf_wren_s4_;
    logic [RF_ADDR_MSB:0] rf_waddr_s4;
    logic load_link_s4_;
    logic [BW-1:0] r2_data_s4;
    logic [3:0] byte_en_s4;
    logic halt_s4;
    logic mtc0_en_s4;

    logic [BW-1:0] alu_out_s5;
    logic atomic_s5;
    logic [BW-1:0] dmem_rdata_s5;
    logic link_wren_s5_;
    logic wb_sel_mem_s5;
    logic rf_wren_s5_;
    logic [RF_ADDR_MSB:0] rf_waddr_s5;
    logic [3:0] byte_en_s5;
    logic halt_s5;
    logic mtc0_en_s5;

    //fwd sigs
    logic [BW-1:0] r1_data_fwd, r2_data_fwd, r1_data_pipe_id_ex_fwd, r2_data_pipe_id_ex_fwd;
    logic [RF_ADDR_MSB:0] r1_addr_s3, r2_addr_s3;
    logic r1_fwd_s4, r2_fwd_s4, r1_fwd_s5, r2_fwd_s5, r1_fwd_s6, r2_fwd_s6;
    logic [BW-1:0] next_pc_fwd;
    logic j_fwd_s4, j_fwd_s5, br_r1_fwd_s4, br_r2_fwd_s4, br_r1_fwd_s5, br_r2_fwd_s5;
    logic [BW-1:0] eq_r1_data_fwd, eq_r2_data_fwd;

    always_comb begin
        priority case(1'b1)
            j_fwd_s4 : next_pc_fwd = alu_out_s4;
            j_fwd_s5 : next_pc_fwd = rf_wdata_s5;
            default  : next_pc_fwd = r1_data;
        endcase
    end

    pc #(
        .BW(BW),
        .EH_ADDR(EH_ADDR)
    )pc(
        .pc_addr, .clk, .rst_, .jreg_addr(next_pc_fwd),
        .jreg, .jmp_addr, .jmp, .br_offset(signed_imm),
        .breq, .brne, .equal, .not_equal,
        .stall_pipe, .exception
    );

    memory #(
        .WORDS(IMEM_EC),
        .BW(BW),
        .BASE_ADDR(IMEM_BASE_ADDR)
    )imem(
        .rdata(imem_rdata), .clk,
        .wdata(ZERO_32),    .wren_(1'b1),
        .addr(pc_addr),     .byte_en(4'b0)
    );

    instr_reg #(
        .BW(BW), .RF_EC(RF_EC), .ALU_OP_BW(ALU_OP_BW),
        .SHAMT_BW(SHAMT_BW), .JMP_MSB(JMP_MSB), .IMM_BW(IMM_BW)
    )instr_reg(
        //inputs
        .clk, .imem_rdata, .rst_,
        .equal, .not_equal, .stall_pipe,

        //outputs
        .r1_addr, .r2_addr, .rf_waddr, .shamt, .alu_op,
        .imm, .jmp_addr, .rf_wren_, .dmem_wren_, .wb_sel_mem,
        .use_imm, .sign_ext_imm_en, .byte_en, .halt(halt_s2), .load_link_,
        .check_link, .atomic, .jmp, .jal, .jreg,
        .breq, .brne, .mfc0_en, .mtc0_en, .exception
    );

    //do sign extension
    assign signed_imm = sign_ext_imm_en ? (BW)'($signed(imm)) : (BW)'($unsigned(imm));

    regfile #(
        .EC(RF_EC),
        .BW(BW)
    )regfile(
        .r1_data, .r2_data, .clk, .rst_, .wren_(rf_wren_s5_),
        .wdata(rf_wdata_s5), .waddr(rf_waddr_s5), .r1_addr,
        .r2_addr, .byte_en(byte_en_s5), .pc_addr, .jal,
        .mfc0_en, .mtc0_en(mtc0_en_s5), .exception
    );

    always_comb begin
        if     (br_r1_fwd_s4) begin eq_r1_data_fwd = alu_out_s4; end
        else if(br_r1_fwd_s5) begin eq_r1_data_fwd = rf_wdata_s5; end
        else                  begin eq_r1_data_fwd = r1_data; end

        if     (br_r2_fwd_s4) begin eq_r2_data_fwd = alu_out_s4; end
        else if(br_r2_fwd_s5) begin eq_r2_data_fwd = rf_wdata_s5; end
        else                  begin eq_r2_data_fwd = r2_data; end
    end

    equality #(
        .BW(BW)
    )equality(
        .equal(equal), .not_equal(not_equal),
        .r1_data(eq_r1_data_fwd), .r2_data(eq_r2_data_fwd)
    );

    assign r1_data_pipe_id_ex_fwd = r1_fwd_s6 ? rf_wdata_s5 : r1_data;
    assign r2_data_pipe_id_ex_fwd = r2_fwd_s6 ? rf_wdata_s5 : r2_data;

    pipe_id_ex pipe_id_ex(
        .clk, .rst_, .stall_pipe,
        .atomic,                            .atomic_s3,
        .wb_sel_mem,                        .wb_sel_mem_s3,
        .check_link,                        .check_link_s3,
        .dmem_wren_,                        .dmem_wren_s3_,
        .rf_wren_,                          .rf_wren_s3_,
        .rf_waddr,                          .rf_waddr_s3,
        .load_link_,                        .load_link_s3_,
        .r1_data(r1_data_pipe_id_ex_fwd),   .r2_data_s3,
        .r2_data(r2_data_pipe_id_ex_fwd),   .r1_data_s3,
        .use_imm,                           .use_imm_s3,
        .signed_imm,                        .signed_imm_s3,
        .shamt,                             .shamt_s3,
        .alu_op,                            .alu_op_s3,
        .byte_en,                           .byte_en_s3,
        .halt_s2,                           .halt_s3,
        .sign_ext_imm_en,                   .signed_imm_en_s3,
        .r1_addr,                           .r1_addr_s3,
        .r2_addr,                           .r2_addr_s3,
        .mtc0_en,                           .mtc0_en_s3
    );

    forward forward(
        //inputs
        .r1_addr_s3, .r2_addr_s3, .rf_wren_s4_, .rf_waddr_s4, .rf_wren_s5_,
        .rf_waddr_s5, .wb_sel_mem_s3, .rf_waddr_s3, .r1_addr, .r2_addr,
        .jreg, .rf_wren_s3_, .wb_sel_mem_s4, .breq, .brne,

        //outputs
        .r1_fwd_s4, .r2_fwd_s4, .r1_fwd_s5, .r2_fwd_s5,
        .stall_pipe, .j_fwd_s4, .j_fwd_s5, .br_r1_fwd_s4, .br_r2_fwd_s4,
        .br_r1_fwd_s5, .br_r2_fwd_s5, .r1_fwd_s6, .r2_fwd_s6
    );

    always_comb begin
        //!link_wren_ is the return value for the atomic instr (sc i think?)
        r1_data_fwd = ZERO_32;
        r2_data_fwd = ZERO_32;

        if(r1_fwd_s4)       begin r1_data_fwd = (atomic_s4 ? (BW)'(!link_wren_) : alu_out_s4); end
        else if(r1_fwd_s5)  begin r1_data_fwd = rf_wdata_s5; end
        else                begin r1_data_fwd = r1_data_s3; end

        if(r2_fwd_s4)       begin r2_data_fwd = (atomic_s4 ? (BW)'(!link_wren_) : alu_out_s4); end
        else if(r2_fwd_s5)  begin r2_data_fwd = rf_wdata_s5; end
        else                begin r2_data_fwd = r2_data_s3; end
    end

    assign alu_in_1     = r1_data_fwd; //always r1_data
    assign alu_in_2     = use_imm_s3 ? signed_imm_s3 : r2_data_fwd;

    alu #(
        .BW(BW),
        .ALU_OP_BW(ALU_OP_BW),
        .SHAMT_BW(SHAMT_BW)
    )alu(
        .data1(alu_in_1),   .data2(alu_in_2),
        .alu_op(alu_op_s3), .shamt(shamt_s3),
        .alu_out(alu_out)
    );

    pipe_ex_mem pipe_ex_mem(
        .clk, .rst_,
        .alu_out,                   .alu_out_s4,
        .atomic_s3,                 .atomic_s4,
        .wb_sel_mem_s3,             .wb_sel_mem_s4,
        .check_link_s3,             .check_link_s4,
        .dmem_wren_s3_,             .dmem_wren_s4_,
        .rf_wren_s3_,               .rf_wren_s4_,
        .rf_waddr_s3,               .rf_waddr_s4,
        .load_link_s3_,             .load_link_s4_,
        .r2_data_s3(r2_data_fwd),   .r2_data_s4,
        .byte_en_s3,                .byte_en_s4,
        .halt_s3,                   .halt_s4,
        .mtc0_en_s3,                .mtc0_en_s4
    );

    assign link_addr_match = (link_addr == alu_out_s4);

    always_comb begin
        unique case(1'b1)
            ~load_link_s4_ : begin //set on load
                next_link_valid = 1'b1;
                next_link_addr = alu_out_s4; //dmem.addr
            end
            check_link_s4 : begin //clear on store (even if fail?)
                next_link_valid = 1'b0;
                next_link_addr = ZERO_32;
            end
            default : begin //no change
                next_link_valid = link_valid;
                next_link_addr = link_addr;
            end
        endcase
    end

    always_ff @(posedge clk or negedge rst_) begin
        if(!rst_) begin
            link_addr <= ZERO_32;
            link_valid <= 1'b0;
        end else if(!dmem_wren_s4_ && (link_addr_match && !check_link_s4)) begin //upsteam of mux, clear on lock breaking write
            link_addr <= link_addr;
            link_valid <= 1'b0;
        end else begin
            link_addr <= next_link_addr;
            link_valid <= next_link_valid;
        end
    end

    //if addr dont match, or valid is not high (lock broken) then forces link_wren_ to read mode, preventing a write
    assign link_wren_ = (check_link_s4 && !link_addr_match) || (check_link_s4 && !link_valid);
    assign use_mem_wren_ =  link_wren_ || (dmem_wren_s4_);

    memory #(
        .WORDS(DMEM_EC),
        .BW(BW),
        .BASE_ADDR(DMEM_BASE_ADDR)
    )dmem(
        .rdata(dmem_rdata), .clk, 
        .wdata(r2_data_s4), .wren_(use_mem_wren_),
        .addr(alu_out_s4), .byte_en(byte_en_s4)
    );

    pipe_mem_wb pipe_mem_wb(
        .clk, .rst_,
        
        .alu_out_s4,    .alu_out_s5,
        .atomic_s4,     .atomic_s5,
        .dmem_rdata,    .dmem_rdata_s5,
        .link_wren_,    .link_wren_s5_,
        .wb_sel_mem_s4, .wb_sel_mem_s5,
        .rf_wren_s4_,   .rf_wren_s5_,
        .rf_waddr_s4,   .rf_waddr_s5,
        .byte_en_s4,    .byte_en_s5,
        .halt_s4,       .halt_s5,
        .mtc0_en_s4,    .mtc0_en_s5
    );

    always_comb begin
        unique case(1'b1)
            wb_sel_mem_s5 : rf_wdata_s5 = dmem_rdata_s5;
            atomic_s5     : rf_wdata_s5 = (BW)'(!link_wren_s5_); //return value for sc
            default       : rf_wdata_s5 = alu_out_s5;
        endcase
    end

    assign halt = halt_s5;

endmodule   



