library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_IF_ID_Register is
end TB_IF_ID_Register;

architecture Behavioral of TB_IF_ID_Register is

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

    constant CLK_PERIOD : time := 10 ns;

    signal Clk_tb     : STD_LOGIC := '0';
    signal Res_tb     : STD_LOGIC := '0';
    signal En_tb      : STD_LOGIC := '0';
    signal Flush_tb   : STD_LOGIC := '0';
    signal Ins_In_tb  : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal PC_In_tb   : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Ins_Out_tb : STD_LOGIC_VECTOR (15 downto 0);
    signal PC_Out_tb  : STD_LOGIC_VECTOR (2 downto 0);
    signal sim_done   : boolean := false;

begin

    UUT : IF_ID_Register
        port map (
            Clk     => Clk_tb,
            Res     => Res_tb,
            En      => En_tb,
            Flush   => Flush_tb,
            Ins_In  => Ins_In_tb,
            PC_In   => PC_In_tb,
            Ins_Out => Ins_Out_tb,
            PC_Out  => PC_Out_tb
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
        Res_tb    <= '1';
        En_tb     <= '1';
        Flush_tb  <= '0';
        Ins_In_tb <= x"8205";
        PC_In_tb  <= "011";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Ins_Out_tb = x"0000" and PC_Out_tb = "000")
            report "TB_IF_ID_Register failed: Reset did not clear outputs"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb    <= '0';
        En_tb     <= '1';
        Ins_In_tb <= x"0650";
        PC_In_tb  <= "100";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Ins_Out_tb = x"0650" and PC_Out_tb = "100")
            report "TB_IF_ID_Register failed: Latch when En=1 failed"
            severity error;

        wait until falling_edge(Clk_tb);
        En_tb     <= '0';
        Ins_In_tb <= x"1E50";
        PC_In_tb  <= "101";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Ins_Out_tb = x"0650" and PC_Out_tb = "100")
            report "TB_IF_ID_Register failed: Hold during stall (En=0) failed"
            severity error;

        wait until falling_edge(Clk_tb);
        En_tb    <= '1';
        Flush_tb <= '1';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Ins_Out_tb = x"0000" and PC_Out_tb = "000")
            report "TB_IF_ID_Register failed: Flush did not insert NOP"
            severity error;

        sim_done <= true;
        report "TB_IF_ID_Register completed successfully" severity note;
        wait;
    end process;

end Behavioral;
