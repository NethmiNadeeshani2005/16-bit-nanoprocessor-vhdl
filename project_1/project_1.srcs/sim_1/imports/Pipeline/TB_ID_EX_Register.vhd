library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_ID_EX_Register is
end TB_ID_EX_Register;

architecture Behavioral of TB_ID_EX_Register is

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

    constant CLK_PERIOD : time := 10 ns;

    signal Clk_tb               : STD_LOGIC := '0';
    signal Res_tb               : STD_LOGIC := '0';
    signal En_tb                : STD_LOGIC := '0';
    signal Flush_tb             : STD_LOGIC := '0';
    signal PC_In_tb             : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal ALU_Op_In_tb         : STD_LOGIC_VECTOR (3 downto 0) := "0000";
    signal Op_A_In_tb           : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Op_B_In_tb           : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Imm_Val_In_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Reg_Dest_In_tb       : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Reg_Sel1_In_tb       : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Reg_Sel2_In_tb       : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Reg_Write_In_tb      : STD_LOGIC := '0';
    signal Flag_Write_In_tb     : STD_LOGIC := '0';
    signal Jump_In_tb           : STD_LOGIC := '0';
    signal Jump_Addr_In_tb      : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Branch_En_In_tb      : STD_LOGIC := '0';
    signal Branch_Type_In_tb    : STD_LOGIC := '0';
    signal Branch_Offset_In_tb  : STD_LOGIC_VECTOR (2 downto 0) := "000";

    signal PC_Out_tb            : STD_LOGIC_VECTOR (2 downto 0);
    signal ALU_Op_Out_tb        : STD_LOGIC_VECTOR (3 downto 0);
    signal Op_A_Out_tb          : STD_LOGIC_VECTOR (15 downto 0);
    signal Op_B_Out_tb          : STD_LOGIC_VECTOR (15 downto 0);
    signal Imm_Val_Out_tb       : STD_LOGIC_VECTOR (15 downto 0);
    signal Reg_Dest_Out_tb      : STD_LOGIC_VECTOR (2 downto 0);
    signal Reg_Sel1_Out_tb      : STD_LOGIC_VECTOR (2 downto 0);
    signal Reg_Sel2_Out_tb      : STD_LOGIC_VECTOR (2 downto 0);
    signal Reg_Write_Out_tb     : STD_LOGIC;
    signal Flag_Write_Out_tb    : STD_LOGIC;
    signal Jump_Out_tb          : STD_LOGIC;
    signal Jump_Addr_Out_tb     : STD_LOGIC_VECTOR (2 downto 0);
    signal Branch_En_Out_tb     : STD_LOGIC;
    signal Branch_Type_Out_tb   : STD_LOGIC;
    signal Branch_Offset_Out_tb : STD_LOGIC_VECTOR (2 downto 0);
    signal sim_done             : boolean := false;

begin

    UUT : ID_EX_Register
        port map (
            Clk               => Clk_tb,
            Res               => Res_tb,
            En                => En_tb,
            Flush             => Flush_tb,
            PC_In             => PC_In_tb,
            ALU_Op_In         => ALU_Op_In_tb,
            Op_A_In           => Op_A_In_tb,
            Op_B_In           => Op_B_In_tb,
            Imm_Val_In        => Imm_Val_In_tb,
            Reg_Dest_In       => Reg_Dest_In_tb,
            Reg_Sel1_In       => Reg_Sel1_In_tb,
            Reg_Sel2_In       => Reg_Sel2_In_tb,
            Reg_Write_In      => Reg_Write_In_tb,
            Flag_Write_In     => Flag_Write_In_tb,
            Jump_In           => Jump_In_tb,
            Jump_Addr_In      => Jump_Addr_In_tb,
            Branch_En_In      => Branch_En_In_tb,
            Branch_Type_In    => Branch_Type_In_tb,
            Branch_Offset_In  => Branch_Offset_In_tb,
            PC_Out            => PC_Out_tb,
            ALU_Op_Out        => ALU_Op_Out_tb,
            Op_A_Out          => Op_A_Out_tb,
            Op_B_Out          => Op_B_Out_tb,
            Imm_Val_Out       => Imm_Val_Out_tb,
            Reg_Dest_Out      => Reg_Dest_Out_tb,
            Reg_Sel1_Out      => Reg_Sel1_Out_tb,
            Reg_Sel2_Out      => Reg_Sel2_Out_tb,
            Reg_Write_Out     => Reg_Write_Out_tb,
            Flag_Write_Out    => Flag_Write_Out_tb,
            Jump_Out          => Jump_Out_tb,
            Jump_Addr_Out     => Jump_Addr_Out_tb,
            Branch_En_Out     => Branch_En_Out_tb,
            Branch_Type_Out   => Branch_Type_Out_tb,
            Branch_Offset_Out => Branch_Offset_Out_tb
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
        Res_tb          <= '1';
        En_tb           <= '1';
        Reg_Write_In_tb <= '1';
        Op_A_In_tb      <= x"1234";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Reg_Write_Out_tb = '0' and Op_A_Out_tb = x"0000")
            report "TB_ID_EX_Register failed: Reset did not clear outputs"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb              <= '0';
        En_tb               <= '1';
        Flush_tb            <= '0';
        PC_In_tb            <= "010";
        ALU_Op_In_tb        <= "0010";
        Op_A_In_tb          <= x"000A";
        Op_B_In_tb          <= x"0014";
        Imm_Val_In_tb       <= x"00FF";
        Reg_Dest_In_tb      <= "111";
        Reg_Sel1_In_tb      <= "001";
        Reg_Sel2_In_tb      <= "010";
        Reg_Write_In_tb     <= '1';
        Flag_Write_In_tb    <= '1';
        Jump_In_tb          <= '0';
        Jump_Addr_In_tb     <= "101";
        Branch_En_In_tb     <= '1';
        Branch_Type_In_tb   <= '1';
        Branch_Offset_In_tb <= "110";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (PC_Out_tb = "010" and ALU_Op_Out_tb = "0010" and
                Op_A_Out_tb = x"000A" and Op_B_Out_tb = x"0014" and
                Imm_Val_Out_tb = x"00FF" and Reg_Dest_Out_tb = "111" and
                Reg_Sel1_Out_tb = "001" and Reg_Sel2_Out_tb = "010" and
                Reg_Write_Out_tb = '1' and Flag_Write_Out_tb = '1' and
                Jump_Out_tb = '0' and Jump_Addr_Out_tb = "101" and
                Branch_En_Out_tb = '1' and Branch_Type_Out_tb = '1' and
                Branch_Offset_Out_tb = "110")
            report "TB_ID_EX_Register failed: Latch when En=1 failed"
            severity error;

        wait until falling_edge(Clk_tb);
        En_tb          <= '0';
        Op_A_In_tb     <= x"BEEF";
        Reg_Dest_In_tb <= "011";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Op_A_Out_tb = x"000A" and Reg_Dest_Out_tb = "111")
            report "TB_ID_EX_Register failed: Hold during stall (En=0) failed"
            severity error;

        wait until falling_edge(Clk_tb);
        En_tb    <= '1';
        Flush_tb <= '1';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Reg_Write_Out_tb = '0' and Flag_Write_Out_tb = '0' and
                Jump_Out_tb = '0' and Branch_En_Out_tb = '0' and
                Op_A_Out_tb = x"0000" and Reg_Dest_Out_tb = "000")
            report "TB_ID_EX_Register failed: Flush did not clear control/data"
            severity error;

        sim_done <= true;
        report "TB_ID_EX_Register completed successfully" severity note;
        wait;
    end process;

end Behavioral;
