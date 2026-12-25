library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Pipeline is
end TB_Pipeline;

architecture Behavioral of TB_Pipeline is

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

    constant CLK_PERIOD : time := 10 ns;

    signal Clk_tb       : STD_LOGIC := '0';
    signal Res_tb       : STD_LOGIC := '0';
    signal Stall_Req_tb : STD_LOGIC := '0';
    signal Ins_In_tb    : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal PC_In_tb     : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal sim_done     : boolean := false;

    signal if_id_ins    : STD_LOGIC_VECTOR (15 downto 0);
    signal if_id_pc     : STD_LOGIC_VECTOR (2 downto 0);

    signal id_alu_op    : STD_LOGIC_VECTOR (3 downto 0);
    signal id_rd        : STD_LOGIC_VECTOR (2 downto 0);
    signal id_rs1       : STD_LOGIC_VECTOR (2 downto 0);
    signal id_rs2       : STD_LOGIC_VECTOR (2 downto 0);
    signal id_imm       : STD_LOGIC_VECTOR (15 downto 0);
    signal id_imm_sel   : STD_LOGIC;
    signal id_rw        : STD_LOGIC;
    signal id_fw        : STD_LOGIC;
    signal id_jmp       : STD_LOGIC;
    signal id_jaddr     : STD_LOGIC_VECTOR (2 downto 0);
    signal id_ben       : STD_LOGIC;
    signal id_btype     : STD_LOGIC;
    signal id_boff      : STD_LOGIC_VECTOR (2 downto 0);

    signal q0, q1, q2, q3, q4, q5, q6, q7 : STD_LOGIC_VECTOR (15 downto 0);
    signal reg_d1, reg_d2                 : STD_LOGIC_VECTOR (15 downto 0);
    signal fwd_a, fwd_b                   : STD_LOGIC;
    signal id_op_a, fwd_b_out, id_op_b    : STD_LOGIC_VECTOR (15 downto 0);

    signal hdu_pc_en, hdu_ifid_en, hdu_ifid_flush : STD_LOGIC;
    signal hdu_idex_en, hdu_idex_flush            : STD_LOGIC;

    signal ex_pc        : STD_LOGIC_VECTOR (2 downto 0);
    signal ex_alu_op    : STD_LOGIC_VECTOR (3 downto 0);
    signal ex_op_a      : STD_LOGIC_VECTOR (15 downto 0);
    signal ex_op_b      : STD_LOGIC_VECTOR (15 downto 0);
    signal ex_imm       : STD_LOGIC_VECTOR (15 downto 0);
    signal ex_rd        : STD_LOGIC_VECTOR (2 downto 0);
    signal ex_rs1       : STD_LOGIC_VECTOR (2 downto 0);
    signal ex_rs2       : STD_LOGIC_VECTOR (2 downto 0);
    signal ex_rw        : STD_LOGIC;
    signal ex_fw        : STD_LOGIC;
    signal ex_jmp       : STD_LOGIC;
    signal ex_jaddr     : STD_LOGIC_VECTOR (2 downto 0);
    signal ex_ben       : STD_LOGIC;
    signal ex_btype     : STD_LOGIC;
    signal ex_boff      : STD_LOGIC_VECTOR (2 downto 0);

    signal alu_res                               : STD_LOGIC_VECTOR (15 downto 0);
    signal alu_c, alu_v, alu_z, alu_n, alu_dz    : STD_LOGIC;
    signal branch_taken                          : STD_LOGIC;
    signal wb_data                               : STD_LOGIC_VECTOR (15 downto 0);
    signal wb_addr                               : STD_LOGIC_VECTOR (2 downto 0);
    signal wb_we                                 : STD_LOGIC;
    signal fl_z, fl_n, fl_v, fl_c, fl_dz         : STD_LOGIC;

begin

    U_IF_ID : IF_ID_Register
        port map (
            Clk     => Clk_tb,
            Res     => Res_tb,
            En      => hdu_ifid_en,
            Flush   => hdu_ifid_flush,
            Ins_In  => Ins_In_tb,
            PC_In   => PC_In_tb,
            Ins_Out => if_id_ins,
            PC_Out  => if_id_pc
        );

    U_Dec : Instruction_Decoder
        port map (
            Ins           => if_id_ins,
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
            Clk        => Clk_tb,
            Res        => Res_tb,
            D          => wb_data,
            Q0 => q0, Q1 => q1, Q2 => q2, Q3 => q3,
            Q4 => q4, Q5 => q5, Q6 => q6, Q7 => q7
        );

    U_Mux_A : Mux_16_8_to_1
        port map (I0 => q0, I1 => q1, I2 => q2, I3 => q3, I4 => q4, I5 => q5, I6 => q6, I7 => q7, S => id_rs1, Y => reg_d1);

    U_Mux_B : Mux_16_8_to_1
        port map (I0 => q0, I1 => q1, I2 => q2, I3 => q3, I4 => q4, I5 => q5, I6 => q6, I7 => q7, S => id_rs2, Y => reg_d2);

    U_Fwd : Forwarding_Unit
        port map (
            ID_Reg_Sel1  => id_rs1,
            ID_Reg_Sel2  => id_rs2,
            EX_Reg_Dest  => ex_rd,
            EX_Reg_Write => wb_we,
            Forward_A    => fwd_a,
            Forward_B    => fwd_b
        );

    U_Fwd_Mux_A : Mux_16_2_to_1 port map (I0 => reg_d1, I1 => alu_res, S => fwd_a, Y => id_op_a);
    U_Fwd_Mux_B : Mux_16_2_to_1 port map (I0 => reg_d2, I1 => alu_res, S => fwd_b, Y => fwd_b_out);
    U_Imm_Mux   : Immediate_MUX port map (Reg_In => fwd_b_out, Imm_In => id_imm, Imm_Sel => id_imm_sel, Op_Out => id_op_b);

    U_HDU : Hazard_Detection_Unit
        port map (
            Branch_Taken => branch_taken,
            Jump_Taken   => ex_jmp,
            Stall_Req    => Stall_Req_tb,
            PC_En        => hdu_pc_en,
            IF_ID_En     => hdu_ifid_en,
            IF_ID_Flush  => hdu_ifid_flush,
            ID_EX_En     => hdu_idex_en,
            ID_EX_Flush  => hdu_idex_flush
        );

    U_ID_EX : ID_EX_Register
        port map (
            Clk => Clk_tb, Res => Res_tb, En => hdu_idex_en, Flush => hdu_idex_flush,
            PC_In => if_id_pc, ALU_Op_In => id_alu_op, Op_A_In => id_op_a, Op_B_In => id_op_b,
            Imm_Val_In => id_imm, Reg_Dest_In => id_rd, Reg_Sel1_In => id_rs1, Reg_Sel2_In => id_rs2,
            Reg_Write_In => id_rw, Flag_Write_In => id_fw, Jump_In => id_jmp, Jump_Addr_In => id_jaddr,
            Branch_En_In => id_ben, Branch_Type_In => id_btype, Branch_Offset_In => id_boff,
            PC_Out => ex_pc, ALU_Op_Out => ex_alu_op, Op_A_Out => ex_op_a, Op_B_Out => ex_op_b,
            Imm_Val_Out => ex_imm, Reg_Dest_Out => ex_rd, Reg_Sel1_Out => ex_rs1, Reg_Sel2_Out => ex_rs2,
            Reg_Write_Out => ex_rw, Flag_Write_Out => ex_fw, Jump_Out => ex_jmp, Jump_Addr_Out => ex_jaddr,
            Branch_En_Out => ex_ben, Branch_Type_Out => ex_btype, Branch_Offset_Out => ex_boff
        );

    U_ALU : ALU
        port map (
            A => ex_op_a, B => ex_op_b, ALU_Op => ex_alu_op,
            Result => alu_res, Carry => alu_c, Overflow => alu_v,
            Zero => alu_z, Negative => alu_n, Div_Zero => alu_dz
        );

    U_Branch : Branch_Control
        port map (
            Branch_En => ex_ben, Branch_Type => ex_btype,
            Op_A => ex_op_a, Op_B => ex_op_b, Branch_Taken => branch_taken
        );

    U_WB : Write_Back
        port map (
            ALU_Result => alu_res, Reg_Dest => ex_rd, Reg_Write => ex_rw, Div_Zero => alu_dz,
            WB_Data => wb_data, WB_Addr => wb_addr, WB_WE => wb_we
        );

    U_Flags : Status_Flags
        port map (
            Clk => Clk_tb, Res => Res_tb, Flag_Write => ex_fw,
            Z_In => alu_z, N_In => alu_n, V_In => alu_v, C_In => alu_c, DZ_In => alu_dz,
            Z_Out => fl_z, N_Out => fl_n, V_Out => fl_v, C_Out => fl_c, DZ_Out => fl_dz
        );

    clk_proc : process
    begin
        while not sim_done loop
            Clk_tb <= '0';
            wait for CLK_PERIOD / 2;
            Clk_tb <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stim_proc : process
    begin
        Res_tb       <= '1';
        Stall_Req_tb <= '0';
        Ins_In_tb    <= x"0000";
        PC_In_tb     <= "000";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;

        wait until falling_edge(Clk_tb);
        Res_tb    <= '0';
        Ins_In_tb <= x"8205";
        PC_In_tb  <= "000";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;

        wait until falling_edge(Clk_tb);
        Ins_In_tb <= x"8443";
        PC_In_tb  <= "001";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (fwd_a = '1' and fwd_b = '0' and id_op_a = x"0005" and id_op_b = x"0003")
            report "TB_Pipeline failed: EX-to-ID forwarding for ADDI R2,R1,3 failed"
            severity error;

        wait until falling_edge(Clk_tb);
        Ins_In_tb <= x"0688";
        PC_In_tb  <= "010";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (q1 = x"0005" and fwd_a = '1' and fwd_b = '0' and id_op_a = x"0008" and id_op_b = x"0005")
            report "TB_Pipeline failed: Forwarding R2 + reading R1 failed"
            severity error;

        wait until falling_edge(Clk_tb);
        Stall_Req_tb <= '1';
        Ins_In_tb    <= x"FFFF";
        PC_In_tb     <= "011";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (q2 = x"0008" and if_id_ins = x"0688" and wb_we = '0' and ex_fw = '0')
            report "TB_Pipeline failed: Stall did not freeze IF_ID or bubble ID_EX"
            severity error;

        wait until falling_edge(Clk_tb);
        Stall_Req_tb <= '0';
        Ins_In_tb    <= x"D250";
        PC_In_tb     <= "011";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;

        wait until falling_edge(Clk_tb);
        Ins_In_tb <= x"8809";
        PC_In_tb  <= "100";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (q3 = x"000D" and branch_taken = '1' and hdu_ifid_flush = '1' and hdu_idex_flush = '1')
            report "TB_Pipeline failed: Taken BEQ did not assert pipeline flush"
            severity error;

        wait until falling_edge(Clk_tb);
        Ins_In_tb <= x"8A07";
        PC_In_tb  <= "101";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (if_id_ins = x"0000" and ex_rw = '0' and ex_fw = '0')
            report "TB_Pipeline failed: Flush did not clear IF_ID and ID_EX"
            severity error;

        wait until falling_edge(Clk_tb);
        Ins_In_tb <= x"3C40";
        PC_In_tb  <= "110";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;

        wait until falling_edge(Clk_tb);
        Ins_In_tb <= x"0000";
        PC_In_tb  <= "111";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (alu_dz = '1' and wb_we = '0')
            report "TB_Pipeline failed: DIV by zero did not suppress write-back"
            severity error;

        wait until falling_edge(Clk_tb);
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (q6 = x"0000" and fl_dz = '1')
            report "TB_Pipeline failed: DZ flag not captured or R6 modified"
            severity error;

        wait until falling_edge(Clk_tb);
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (fl_dz = '1')
            report "TB_Pipeline failed: NOP modified Status_Flags"
            severity error;

        sim_done <= true;
        report "TB_Pipeline completed successfully" severity note;
        wait;
    end process;

end Behavioral;
