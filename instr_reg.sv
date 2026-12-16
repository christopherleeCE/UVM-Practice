// instruction register and instruction decode
module instr_reg import cpu_pkg::*; #(
    parameter BW          = 32,
    parameter RF_EC       = 32,
    parameter RF_ADDR_MSB = $clog2(RF_EC)-1,
    parameter ALU_OP_BW   = 4,
    parameter SHAMT_BW    = 5,
    parameter JMP_MSB     = 25,
    parameter IMM_BW      = 16,
    parameter BYTES       = BW/8
)(
    input logic          clk,
    input logic [BW-1:0] imem_rdata,
    input logic          rst_,
    input logic          equal,     //alu inputs were equal
    input logic          not_equal, //alu inputs were not equal
    input logic          stall_pipe, //stalling for data hazard

    output logic [RF_ADDR_MSB:0] r1_addr,
    output logic [RF_ADDR_MSB:0] r2_addr,
    output logic [RF_ADDR_MSB:0] rf_waddr,
    output logic  [SHAMT_BW-1:0] shamt,
    output logic [ALU_OP_BW-1:0] alu_op,
    output logic    [IMM_BW-1:0] imm,             //raw im decoded from instr
    output logic     [JMP_MSB:0] jmp_addr,
    output logic                 rf_wren_,
    output logic                 dmem_wren_,
    output logic                 wb_sel_mem,
    output logic                 use_imm,         //use processed imm at alu
    output logic                 sign_ext_imm_en, //sign ext the imm
    output logic     [BYTES-1:0] byte_en,
    output logic                 halt,
    output logic                 load_link_, //ll instruction
    output logic                 check_link, //sc instruction
    output logic                 atomic,     //ll and sc instr
    output logic                 jmp,        //j and jal
    output logic                 jal,        //just jal
    output logic                 jreg,       //just jr
    output logic                 breq,       //branching instrs
    output logic                 brne,       //branching instrs
    output logic                 mfc0_en,    //move to and from crypto regs
    output logic                 mtc0_en,    //move to and from crypto regs
    output logic                 exception   //goes high on badinstr
);

    localparam OP_BW = 6;    
    localparam FUNC_BW = 6;
    localparam OP_MSB = 31;    //the msb's position in the 32bit instr
    localparam RS_MSB = 25;    //the msb's position in the 32bit instr
    localparam RT_MSB = 20;    //the msb's position in the 32bit instr
    localparam RD_MSB = 15;    //the msb's position in the 32bit instr
    localparam SHAMT_MSB = 10; //the msb's position in the 32bit instr
    localparam FUNC_MSB = 5;   //the msb's position in the 32bit instr
    localparam FUNC_JTYPE = 6'h0;
    localparam OP_RTYPE = 6'h0;
    localparam OP_JTYPE1 = 6'h2;
    localparam OP_JTYPE2 = 6'h3;
    localparam NOP = 32'h0000_0020;
    localparam OPFUNC_MSB = 11;
    localparam RA_REG_ADDR = (RF_ADDR_MSB+1)'(31);
    localparam RF_ADDR_ZERO = (RF_ADDR_MSB+1)'(1'b0);

    logic [BW-1:0]        instr;
    logic [OP_BW-1:0]     opcode;
    logic [FUNC_BW-1:0]   func;
    logic [RF_ADDR_MSB:0] rs;
    logic [RF_ADDR_MSB:0] rt;
    logic [RF_ADDR_MSB:0] rd;
    logic                 rt_is_src;
    logic                 stall;

    logic [RF_ADDR_MSB:0] rf_waddr_tmp, r2_addr_tmp;
    logic [OPFUNC_MSB:0] opfunc, opfunc_raw;
    logic [FUNC_BW-1:0]  func_raw;

    logic r_type, j_type, i_type;
    logic branch_or_jmp;

    assign func_raw   = instr[FUNC_MSB-:FUNC_BW];
    assign opfunc_raw = {opcode, func_raw};


    assign opfunc = {opcode, func};
    assign branch_or_jmp =
        ((BEQ == opfunc) && equal)     ||
        ((BNE == opfunc) && not_equal) ||
        ((J == opfunc))                ||
        ((JR == opfunc))               ;


    always_ff @(posedge clk or negedge rst_) begin
        if(!rst_) begin
            instr <= NOP;
        end else if(stall_pipe || halt) begin
            instr <= instr;
        end else if(branch_or_jmp || exception)begin
            instr <= NOP;
        end else begin
            instr <= imem_rdata;
        end
    end

    //raw instr feilds
    assign opcode = instr[OP_MSB-:OP_BW];
    assign rs     = instr[RS_MSB-:RF_ADDR_BW];
    assign rt     = instr[RT_MSB-:RF_ADDR_BW];
    assign rd     = instr[RD_MSB-:RF_ADDR_BW];

    assign r_type = (opcode == OP_RTYPE) || (opfunc_raw == MXC0);
    assign j_type = (func == FUNC_JTYPE) && ((opcode == OP_JTYPE1) || (opcode == OP_JTYPE2));
    assign i_type = !(r_type || j_type);

    assign rt_is_src = 
        (r_type)                            || 
        (BEQ[OPFUNC_MSB-:OP_BW] == opcode)  ||
        (BNE[OPFUNC_MSB-:OP_BW] == opcode)  ||
        (SW[OPFUNC_MSB-:OP_BW] == opcode)   ||
        (SH[OPFUNC_MSB-:OP_BW] == opcode)   ||
        (SB[OPFUNC_MSB-:OP_BW] == opcode)   ||
        (SC[OPFUNC_MSB-:OP_BW] == opcode)   ;

    assign r1_addr = rs;
    assign r2_addr_tmp = rt_is_src ? rt : RF_ADDR_ZERO; //if rt is source, use rt if not set to zero, (instr will have imm)

    always_comb begin 
        unique case(1'b1)
            rt_is_src && !check_link : rf_waddr_tmp = rd;
            rt_is_src && check_link  : rf_waddr_tmp = rt; //sc is execption, rt is source and desintaiton
            jal                      : rf_waddr_tmp = RA_REG_ADDR;
            default                  : rf_waddr_tmp = rt;
        endcase 
    end
    assign shamt    = (opfunc == LUI) ? 5'd16 : instr[SHAMT_MSB-:SHAMT_BW]; //reuse sll for lui instruction
    assign func     = r_type ? func_raw : ((FUNC_BW)'(0));    //if i type, zero out func for case below
    assign imm      = instr[IMM_BW-1:0];
    assign jmp_addr = instr[RS_MSB:0];

    //swap waddr and r2_addr if we are doing mfc0
    assign rf_waddr = mfc0_en ? r2_addr_tmp : rf_waddr_tmp;
    assign r2_addr  = mfc0_en ? rf_waddr_tmp : r2_addr_tmp;

    //ctrl sigs
    always_comb begin

        rf_wren_        = 1'b1;
        dmem_wren_      = 1'b1;
        alu_op          = ALU_PASS1;
        use_imm         = 1'b0;
        wb_sel_mem      = 1'b0;
        sign_ext_imm_en = 1'b0;
        halt       = 1'b0;
        byte_en    = 4'hF;
        load_link_ = 1'b1;
        check_link = 1'b0;
        atomic     = 1'b0;
        jmp        = 1'b0;
        stall      = 1'b0;
        breq       = 1'b0;
        brne       = 1'b0;
        jal        = 1'b0;
        jreg       = 1'b0;
        exception  = 1'b0;
        mfc0_en    = 1'b0;
        mtc0_en    = 1'b0;

        case (opfunc)
            ADD: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_ADD;
            end
            ADDI: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_ADD;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
            end
            ADDIU: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_ADD;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
            end
            ADDU: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_ADD;
            end
            AND: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_AND;
            end
            ANDI: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_AND;
                use_imm = 1'b1;
            end
            BEQ: begin
                breq = 1'b1;
                sign_ext_imm_en = 1'b1;
            end
            BNE: begin
                brne = 1'b1;
                sign_ext_imm_en = 1'b1;
            end
            LW: begin
                alu_op = ALU_ADD;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
                wb_sel_mem = 1'b1;
                rf_wren_ = 1'b0;
            end
            NOR: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_NOR;
            end
            OR: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_OR;
            end
            ORI: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_OR;
                use_imm = 1'b1;
            end
            SLL: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_SLL;
            end
            SRL: begin
                rf_wren_ = 1'b0;
                alu_op = (rs == RF_ADDR_ZERO) ? ALU_SRL : ALU_ROTR;
            end
            SW: begin
                dmem_wren_ = 1'b0;
                alu_op = ALU_ADD;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
            end
            SUB: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_SUB;
            end
            SUBU: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_SUB;
            end
            SRA: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_SRA;
            end
            J: begin
                jmp = 1'b1;
            end
            JAL: begin
                jmp = 1'b1;
                jal = 1'b1;
            end
            JR: begin
                jreg = 1'b1;
            end
            LBU: begin
                alu_op = ALU_ADD;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
                wb_sel_mem = 1'b1;
                rf_wren_ = 1'b0;
                byte_en = 4'b0001;
            end
            LHU: begin
                alu_op = ALU_ADD;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
                wb_sel_mem = 1'b1;
                rf_wren_ = 1'b0;
                byte_en = 4'b0011;
            end
            LL: begin
                alu_op = ALU_ADD;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
                wb_sel_mem = 1'b1;
                rf_wren_ = 1'b0;
                load_link_ = 1'b0;
            end
            LUI: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_SLL;
                use_imm = 1'b1;
            end
            SB: begin
                dmem_wren_ = 1'b0;
                alu_op = ALU_ADD;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
                byte_en = 4'b0001;
            end
            SC: begin
                dmem_wren_ = 1'b0;
                alu_op = ALU_ADD;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
                check_link = 1'b1;
                atomic = 1'b1;
                rf_wren_ = 1'b0;
            end
            SH: begin
                dmem_wren_ = 1'b0;
                alu_op = ALU_ADD;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
                byte_en = 4'b0011;
            end
            SLT: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_LTS;
            end
            SLTI: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_LTS;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
            end
            SLTIU: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_LTU;
                use_imm = 1'b1;
                sign_ext_imm_en = 1'b1;
            end
            SLTU: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_LTU;
            end
            BREV  : begin
                rf_wren_ = 1'b0;
                alu_op = ALU_BREV;
            end
            XOR: begin
                rf_wren_ = 1'b0;
                alu_op = ALU_XOR;
            end
            XORI  : begin
                rf_wren_ = 1'b0;
                alu_op = ALU_XOR;
                use_imm = 1'b1;
            end
            //LOL!!!!!!!!!, this is @ SRL case above
            // ROTR  : begin
            //    rf_wren_ = 1'b0;
            //    alu_op = ALU_ROTR;
            // end
            BSWP  : begin
                rf_wren_ = 1'b0;
                alu_op = ALU_BSWP;
            end
            MXC0  : begin
                if(rs == (RF_ADDR_MSB+1)'(4)) begin //mtc0
                    mtc0_en = 1'b1; 
                    alu_op = ALU_PASS2;
                end else if(rs == RF_ADDR_ZERO) begin //mfc0
                    mfc0_en = 1'b1; 
                    alu_op = ALU_PASS2;
                    rf_wren_ = 1'b0;
                end
            end
            HALT: begin
                halt = 1'b1;
            end
            default: begin
                        exception = 1'b1;
                    end
        endcase
    end
endmodule





