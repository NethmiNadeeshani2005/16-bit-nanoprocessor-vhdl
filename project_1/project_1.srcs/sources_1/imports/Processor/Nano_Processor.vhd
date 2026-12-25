library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Nano_Processor is
    Generic (
        CLK_DIV : integer := 1
    );
    Port (
        Clk      : in  STD_LOGIC;
        Reset    : in  STD_LOGIC;
        Answer   : out STD_LOGIC_VECTOR (15 downto 0);
        Zero     : out STD_LOGIC;
        Negative : out STD_LOGIC;
        Overflow : out STD_LOGIC;
        Carry    : out STD_LOGIC;
        Div_Zero : out STD_LOGIC
    );
end Nano_Processor;

architecture Behavioral of Nano_Processor is

    component Slow_Clk
        Generic (
            DIV_MAX : integer := 1
        );
        Port (
            Clk_in  : in  STD_LOGIC;
            Clk_out : out STD_LOGIC
        );
    end component;

    component Program_Counter
        Port (
            D   : in  STD_LOGIC_VECTOR (2 downto 0);
            En  : in  STD_LOGIC;
            Clk : in  STD_LOGIC;
            Res : in  STD_LOGIC;
            Q   : out STD_LOGIC_VECTOR (2 downto 0)
        );
    end component;

    component PC_Control
        Port (
            PC_Curr       : in  STD_LOGIC_VECTOR (2 downto 0);
            Branch_PC     : in  STD_LOGIC_VECTOR (2 downto 0);
            Branch_Offset : in  STD_LOGIC_VECTOR (2 downto 0);
            Branch_Taken  : in  STD_LOGIC;
            Jump_Taken    : in  STD_LOGIC;
            Jump_Addr     : in  STD_LOGIC_VECTOR (2 downto 0);
            PC_Seq        : out STD_LOGIC_VECTOR (2 downto 0);
            PC_Next       : out STD_LOGIC_VECTOR (2 downto 0)
        );
    end component;

    component Program_Rom
        Port (
            memory_select   : in  STD_LOGIC_VECTOR (2 downto 0);
            instruction_bus : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    component IF_ID_Register
        Port (
            Clk     : in  STD_LOGIC;
            Res     : in  STD_LOGIC;
            En      : in  STD_LOGIC;
            Flush   : in  STD_LOGIC;
            Ins_In  : in  STD_LOGIC_VECTOR (15 downto 0);
            PC_In   : in  STD_LOGIC_VECTOR (2 downto 0);
            Ins_Out : out STD_LOGIC_VECTOR (15 downto 0);
            PC_Out  : out STD_LOGIC_VECTOR (2 downto 0)
        );
    end component;

    component Instruction_Decoder
        Port (
            Ins           : in  STD_LOGIC_VECTOR (15 downto 0);
            ALU_Op        : out STD_LOGIC_VECTOR (3 downto 0);
            Reg_Dest      : out STD_LOGIC_VECTOR (2 downto 0);
            Reg_Sel1      : out STD_LOGIC_VECTOR (2 downto 0);
            Reg_Sel2      : out STD_LOGIC_VECTOR (2 downto 0);
            Imm_Val       : out STD_LOGIC_VECTOR (15 downto 0);
            Imm_Sel       : out STD_LOGIC;
            Reg_Write     : out STD_LOGIC;
            Flag_Write    : out STD_LOGIC;
            Jump          : out STD_LOGIC;
            Jump_Addr     : out STD_LOGIC_VECTOR (2 downto 0);
            Branch_En     : out STD_LOGIC;
            Branch_Type   : out STD_LOGIC;
            Branch_Offset : out STD_LOGIC_VECTOR (2 downto 0)
        );
    end component;

    component Reg_Bank
        Port (
            Write_Addr : in  STD_LOGIC_VECTOR (2 downto 0);
            WE         : in  STD_LOGIC;
            Clk        : in  STD_LOGIC;
            Res        : in  STD_LOGIC;
            D          : in  STD_LOGIC_VECTOR (15 downto 0);
            Q0         : out STD_LOGIC_VECTOR (15 downto 0);
            Q1         : out STD_LOGIC_VECTOR (15 downto 0);
            Q2         : out STD_LOGIC_VECTOR (15 downto 0);
            Q3         : out STD_LOGIC_VECTOR (15 downto 0);
            Q4         : out STD_LOGIC_VECTOR (15 downto 0);
            Q5         : out STD_LOGIC_VECTOR (15 downto 0);
            Q6         : out STD_LOGIC_VECTOR (15 downto 0);
            Q7         : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    component Mux_16_8_to_1
        Port (
            I0 : in  STD_LOGIC_VECTOR (15 downto 0);
            I1 : in  STD_LOGIC_VECTOR (15 downto 0);
            I2 : in  STD_LOGIC_VECTOR (15 downto 0);
            I3 : in  STD_LOGIC_VECTOR (15 downto 0);
            I4 : in  STD_LOGIC_VECTOR (15 downto 0);
            I5 : in  STD_LOGIC_VECTOR (15 downto 0);
            I6 : in  STD_LOGIC_VECTOR (15 downto 0);
            I7 : in  STD_LOGIC_VECTOR (15 downto 0);
            S  : in  STD_LOGIC_VECTOR (2 downto 0);
            Y  : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    component Mux_16_2_to_1
        Port (
            I0 : in  STD_LOGIC_VECTOR (15 downto 0);
            I1 : in  STD_LOGIC_VECTOR (15 downto 0);
            S  : in  STD_LOGIC;
            Y  : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    component Immediate_MUX
        Port (
            Reg_In  : in  STD_LOGIC_VECTOR (15 downto 0);
            Imm_In  : in  STD_LOGIC_VECTOR (15 downto 0);
            Imm_Sel : in  STD_LOGIC;
            Op_Out  : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    component Forwarding_Unit
        Port (
            ID_Reg_Sel1  : in  STD_LOGIC_VECTOR (2 downto 0);
            ID_Reg_Sel2  : in  STD_LOGIC_VECTOR (2 downto 0);
            EX_Reg_Dest  : in  STD_LOGIC_VECTOR (2 downto 0);
            EX_Reg_Write : in  STD_LOGIC;
            Forward_A    : out STD_LOGIC;
            Forward_B    : out STD_LOGIC
        );
    end component;

    component Hazard_Detection_Unit
        Port (
            Branch_Taken : in  STD_LOGIC;
            Jump_Taken   : in  STD_LOGIC;
            Stall_Req    : in  STD_LOGIC;
            PC_En        : out STD_LOGIC;
            IF_ID_En     : out STD_LOGIC;
            IF_ID_Flush  : out STD_LOGIC;
            ID_EX_En     : out STD_LOGIC;
            ID_EX_Flush  : out STD_LOGIC
        );
    end component;

    component ID_EX_Register
        Port (
            Clk               : in  STD_LOGIC;
            Res               : in  STD_LOGIC;
            En                : in  STD_LOGIC;
            Flush             : in  STD_LOGIC;
            PC_In             : in  STD_LOGIC_VECTOR (2 downto 0);
            ALU_Op_In         : in  STD_LOGIC_VECTOR (3 downto 0);
            Op_A_In           : in  STD_LOGIC_VECTOR (15 downto 0);
            Op_B_In           : in  STD_LOGIC_VECTOR (15 downto 0);
            Imm_Val_In        : in  STD_LOGIC_VECTOR (15 downto 0);
            Reg_Dest_In       : in  STD_LOGIC_VECTOR (2 downto 0);
            Reg_Sel1_In       : in  STD_LOGIC_VECTOR (2 downto 0);
            Reg_Sel2_In       : in  STD_LOGIC_VECTOR (2 downto 0);
            Reg_Write_In      : in  STD_LOGIC;
            Flag_Write_In     : in  STD_LOGIC;
            Jump_In           : in  STD_LOGIC;
            Jump_Addr_In      : in  STD_LOGIC_VECTOR (2 downto 0);
            Branch_En_In      : in  STD_LOGIC;
            Branch_Type_In    : in  STD_LOGIC;
            Branch_Offset_In  : in  STD_LOGIC_VECTOR (2 downto 0);
            PC_Out            : out STD_LOGIC_VECTOR (2 downto 0);
            ALU_Op_Out        : out STD_LOGIC_VECTOR (3 downto 0);
            Op_A_Out          : out STD_LOGIC_VECTOR (15 downto 0);
            Op_B_Out          : out STD_LOGIC_VECTOR (15 downto 0);
            Imm_Val_Out       : out STD_LOGIC_VECTOR (15 downto 0);
            Reg_Dest_Out      : out STD_LOGIC_VECTOR (2 downto 0);
            Reg_Sel1_Out      : out STD_LOGIC_VECTOR (2 downto 0);
            Reg_Sel2_Out      : out STD_LOGIC_VECTOR (2 downto 0);
            Reg_Write_Out     : out STD_LOGIC;
            Flag_Write_Out    : out STD_LOGIC;
            Jump_Out          : out STD_LOGIC;
            Jump_Addr_Out     : out STD_LOGIC_VECTOR (2 downto 0);
            Branch_En_Out     : out STD_LOGIC;
            Branch_Type_Out   : out STD_LOGIC;
            Branch_Offset_Out : out STD_LOGIC_VECTOR (2 downto 0)
        );
    end component;

    component ALU
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            ALU_Op   : in  STD_LOGIC_VECTOR (3 downto 0);
            Result   : out STD_LOGIC_VECTOR (15 downto 0);
            Carry    : out STD_LOGIC;
            Overflow : out STD_LOGIC;
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC;
            Div_Zero : out STD_LOGIC
        );
    end component;

    component Branch_Control
        Port (
            Branch_En    : in  STD_LOGIC;
            Branch_Type  : in  STD_LOGIC;
            Op_A         : in  STD_LOGIC_VECTOR (15 downto 0);
            Op_B         : in  STD_LOGIC_VECTOR (15 downto 0);
            Branch_Taken : out STD_LOGIC
        );
    end component;

    component Write_Back
        Port (
            ALU_Result : in  STD_LOGIC_VECTOR (15 downto 0);
            Reg_Dest   : in  STD_LOGIC_VECTOR (2 downto 0);
            Reg_Write  : in  STD_LOGIC;
            Div_Zero   : in  STD_LOGIC;
            WB_Data    : out STD_LOGIC_VECTOR (15 downto 0);
            WB_Addr    : out STD_LOGIC_VECTOR (2 downto 0);
            WB_WE      : out STD_LOGIC
        );
    end component;

    component Status_Flags
        Port (
            Clk        : in  STD_LOGIC;
            Res        : in  STD_LOGIC;
            Flag_Write : in  STD_LOGIC;
            Z_In       : in  STD_LOGIC;
            N_In       : in  STD_LOGIC;
            V_In       : in  STD_LOGIC;
            C_In       : in  STD_LOGIC;
            DZ_In      : in  STD_LOGIC;
            Z_Out      : out STD_LOGIC;
            N_Out      : out STD_LOGIC;
            V_Out      : out STD_LOGIC;
            C_Out      : out STD_LOGIC;
            DZ_Out     : out STD_LOGIC
        );
    end component;

    signal proc_clk         : STD_LOGIC;

    signal pc_if            : STD_LOGIC_VECTOR (2 downto 0);
    signal pc_seq           : STD_LOGIC_VECTOR (2 downto 0);
    signal pc_next          : STD_LOGIC_VECTOR (2 downto 0);
    signal ins_if           : STD_LOGIC_VECTOR (15 downto 0);

    signal ins_id           : STD_LOGIC_VECTOR (15 downto 0);
    signal pc_id            : STD_LOGIC_VECTOR (2 downto 0);

    signal id_alu_op        : STD_LOGIC_VECTOR (3 downto 0);
    signal id_rd            : STD_LOGIC_VECTOR (2 downto 0);
    signal id_rs1           : STD_LOGIC_VECTOR (2 downto 0);
    signal id_rs2           : STD_LOGIC_VECTOR (2 downto 0);
    signal id_imm           : STD_LOGIC_VECTOR (15 downto 0);
    signal id_imm_sel       : STD_LOGIC;
    signal id_rw            : STD_LOGIC;
    signal id_fw            : STD_LOGIC;
    signal id_jmp           : STD_LOGIC;
    signal id_jaddr         : STD_LOGIC_VECTOR (2 downto 0);
    signal id_ben           : STD_LOGIC;
    signal id_btype         : STD_LOGIC;
    signal id_boff          : STD_LOGIC_VECTOR (2 downto 0);

    signal q0, q1, q2, q3   : STD_LOGIC_VECTOR (15 downto 0);
    signal q4, q5, q6, q7   : STD_LOGIC_VECTOR (15 downto 0);
    signal reg_d1, reg_d2   : STD_LOGIC_VECTOR (15 downto 0);
    signal fwd_a, fwd_b     : STD_LOGIC;
    signal id_op_a          : STD_LOGIC_VECTOR (15 downto 0);
    signal fwd_b_out        : STD_LOGIC_VECTOR (15 downto 0);
    signal id_op_b          : STD_LOGIC_VECTOR (15 downto 0);

    signal hdu_pc_en        : STD_LOGIC;
    signal hdu_ifid_en      : STD_LOGIC;
    signal hdu_ifid_flush   : STD_LOGIC;
    signal hdu_idex_en      : STD_LOGIC;
    signal hdu_idex_flush   : STD_LOGIC;

    signal ex_pc            : STD_LOGIC_VECTOR (2 downto 0);
    signal ex_alu_op        : STD_LOGIC_VECTOR (3 downto 0);
    signal ex_op_a          : STD_LOGIC_VECTOR (15 downto 0);
    signal ex_op_b          : STD_LOGIC_VECTOR (15 downto 0);
    signal ex_imm           : STD_LOGIC_VECTOR (15 downto 0);
    signal ex_rd            : STD_LOGIC_VECTOR (2 downto 0);
    signal ex_rs1           : STD_LOGIC_VECTOR (2 downto 0);
    signal ex_rs2           : STD_LOGIC_VECTOR (2 downto 0);
    signal ex_rw            : STD_LOGIC;
    signal ex_fw            : STD_LOGIC;
    signal ex_jmp           : STD_LOGIC;
    signal ex_jaddr         : STD_LOGIC_VECTOR (2 downto 0);
    signal ex_ben           : STD_LOGIC;
    signal ex_btype         : STD_LOGIC;
    signal ex_boff          : STD_LOGIC_VECTOR (2 downto 0);

    signal alu_res          : STD_LOGIC_VECTOR (15 downto 0);
    signal alu_c            : STD_LOGIC;
    signal alu_v            : STD_LOGIC;
    signal alu_z            : STD_LOGIC;
    signal alu_n            : STD_LOGIC;
    signal alu_dz           : STD_LOGIC;

    signal branch_taken     : STD_LOGIC;
    signal wb_data          : STD_LOGIC_VECTOR (15 downto 0);
    signal wb_addr          : STD_LOGIC_VECTOR (2 downto 0);
    signal wb_we            : STD_LOGIC;

begin

    U_Slow_Clk : Slow_Clk
        generic map (
            DIV_MAX => CLK_DIV
        )
        port map (
            Clk_in  => Clk,
            Clk_out => proc_clk
        );

    U_PC : Program_Counter
        port map (
            D   => pc_next,
            En  => hdu_pc_en,
            Clk => proc_clk,
            Res => Reset,
            Q   => pc_if
        );

    U_PC_Control : PC_Control
        port map (
            PC_Curr       => pc_if,
            Branch_PC     => ex_pc,
            Branch_Offset => ex_boff,
            Branch_Taken  => branch_taken,
            Jump_Taken    => ex_jmp,
            Jump_Addr     => ex_jaddr,
            PC_Seq        => pc_seq,
            PC_Next       => pc_next
        );

    U_Program_Rom : Program_Rom
        port map (
            memory_select   => pc_if,
            instruction_bus => ins_if
        );

    U_IF_ID : IF_ID_Register
        port map (
            Clk     => proc_clk,
            Res     => Reset,
            En      => hdu_ifid_en,
            Flush   => hdu_ifid_flush,
            Ins_In  => ins_if,
            PC_In   => pc_if,
            Ins_Out => ins_id,
            PC_Out  => pc_id
        );

    U_Instruction_Decoder : Instruction_Decoder
        port map (
            Ins           => ins_id,
            ALU_Op        => id_alu_op,
            Reg_Dest      => id_rd,
            Reg_Sel1      => id_rs1,
            Reg_Sel2      => id_rs2,
            Imm_Val       => id_imm,
            Imm_Sel       => id_imm_sel,
            Reg_Write     => id_rw,
            Flag_Write    => id_fw,
            Jump          => id_jmp,
            Jump_Addr     => id_jaddr,
            Branch_En     => id_ben,
            Branch_Type   => id_btype,
            Branch_Offset => id_boff
        );

    U_Reg_Bank : Reg_Bank
        port map (
            Write_Addr => wb_addr,
            WE         => wb_we,
            Clk        => proc_clk,
            Res        => Reset,
            D          => wb_data,
            Q0 => q0, Q1 => q1, Q2 => q2, Q3 => q3,
            Q4 => q4, Q5 => q5, Q6 => q6, Q7 => q7
        );

    U_Op_Mux_A : Mux_16_8_to_1
        port map (
            I0 => q0, I1 => q1, I2 => q2, I3 => q3,
            I4 => q4, I5 => q5, I6 => q6, I7 => q7,
            S  => id_rs1,
            Y  => reg_d1
        );

    U_Op_Mux_B : Mux_16_8_to_1
        port map (
            I0 => q0, I1 => q1, I2 => q2, I3 => q3,
            I4 => q4, I5 => q5, I6 => q6, I7 => q7,
            S  => id_rs2,
            Y  => reg_d2
        );

    U_Forwarding_Unit : Forwarding_Unit
        port map (
            ID_Reg_Sel1  => id_rs1,
            ID_Reg_Sel2  => id_rs2,
            EX_Reg_Dest  => ex_rd,
            EX_Reg_Write => wb_we,
            Forward_A    => fwd_a,
            Forward_B    => fwd_b
        );

    U_Fwd_Mux_A : Mux_16_2_to_1
        port map (
            I0 => reg_d1,
            I1 => alu_res,
            S  => fwd_a,
            Y  => id_op_a
        );

    U_Fwd_Mux_B : Mux_16_2_to_1
        port map (
            I0 => reg_d2,
            I1 => alu_res,
            S  => fwd_b,
            Y  => fwd_b_out
        );

    U_Immediate_MUX : Immediate_MUX
        port map (
            Reg_In  => fwd_b_out,
            Imm_In  => id_imm,
            Imm_Sel => id_imm_sel,
            Op_Out  => id_op_b
        );

    U_Hazard_Detection : Hazard_Detection_Unit
        port map (
            Branch_Taken => branch_taken,
            Jump_Taken   => ex_jmp,
            Stall_Req    => '0',
            PC_En        => hdu_pc_en,
            IF_ID_En     => hdu_ifid_en,
            IF_ID_Flush  => hdu_ifid_flush,
            ID_EX_En     => hdu_idex_en,
            ID_EX_Flush  => hdu_idex_flush
        );

    U_ID_EX : ID_EX_Register
        port map (
            Clk               => proc_clk,
            Res               => Reset,
            En                => hdu_idex_en,
            Flush             => hdu_idex_flush,
            PC_In             => pc_id,
            ALU_Op_In         => id_alu_op,
            Op_A_In           => id_op_a,
            Op_B_In           => id_op_b,
            Imm_Val_In        => id_imm,
            Reg_Dest_In       => id_rd,
            Reg_Sel1_In       => id_rs1,
            Reg_Sel2_In       => id_rs2,
            Reg_Write_In      => id_rw,
            Flag_Write_In     => id_fw,
            Jump_In           => id_jmp,
            Jump_Addr_In      => id_jaddr,
            Branch_En_In      => id_ben,
            Branch_Type_In    => id_btype,
            Branch_Offset_In  => id_boff,
            PC_Out            => ex_pc,
            ALU_Op_Out        => ex_alu_op,
            Op_A_Out          => ex_op_a,
            Op_B_Out          => ex_op_b,
            Imm_Val_Out       => ex_imm,
            Reg_Dest_Out      => ex_rd,
            Reg_Sel1_Out      => ex_rs1,
            Reg_Sel2_Out      => ex_rs2,
            Reg_Write_Out     => ex_rw,
            Flag_Write_Out    => ex_fw,
            Jump_Out          => ex_jmp,
            Jump_Addr_Out     => ex_jaddr,
            Branch_En_Out     => ex_ben,
            Branch_Type_Out   => ex_btype,
            Branch_Offset_Out => ex_boff
        );

    U_ALU : ALU
        port map (
            A        => ex_op_a,
            B        => ex_op_b,
            ALU_Op   => ex_alu_op,
            Result   => alu_res,
            Carry    => alu_c,
            Overflow => alu_v,
            Zero     => alu_z,
            Negative => alu_n,
            Div_Zero => alu_dz
        );

    U_Branch_Control : Branch_Control
        port map (
            Branch_En    => ex_ben,
            Branch_Type  => ex_btype,
            Op_A         => ex_op_a,
            Op_B         => ex_op_b,
            Branch_Taken => branch_taken
        );

    U_Write_Back : Write_Back
        port map (
            ALU_Result => alu_res,
            Reg_Dest   => ex_rd,
            Reg_Write  => ex_rw,
            Div_Zero   => alu_dz,
            WB_Data    => wb_data,
            WB_Addr    => wb_addr,
            WB_WE      => wb_we
        );

    U_Status_Flags : Status_Flags
        port map (
            Clk        => proc_clk,
            Res        => Reset,
            Flag_Write => ex_fw,
            Z_In       => alu_z,
            N_In       => alu_n,
            V_In       => alu_v,
            C_In       => alu_c,
            DZ_In      => alu_dz,
            Z_Out      => Zero,
            N_Out      => Negative,
            V_Out      => Overflow,
            C_Out      => Carry,
            DZ_Out     => Div_Zero
        );

    Answer <= q7;

end Behavioral;
