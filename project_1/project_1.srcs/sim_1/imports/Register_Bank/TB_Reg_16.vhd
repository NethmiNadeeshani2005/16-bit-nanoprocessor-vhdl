library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Reg_16 is
end TB_Reg_16;

architecture Behavioral of TB_Reg_16 is

    component Reg_16
        Port (
            En  : in  STD_LOGIC;
            Clk : in  STD_LOGIC;
            Res : in  STD_LOGIC;
            D   : in  STD_LOGIC_VECTOR (15 downto 0);
            Q   : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;

    signal En_tb    : STD_LOGIC := '0';
    signal Clk_tb   : STD_LOGIC := '0';
    signal Res_tb   : STD_LOGIC := '0';
    signal D_tb     : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Q_tb     : STD_LOGIC_VECTOR (15 downto 0);
    signal sim_done : boolean := false;

begin

    UUT : Reg_16
        port map (
            En  => En_tb,
            Clk => Clk_tb,
            Res => Res_tb,
            D   => D_tb,
            Q   => Q_tb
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
        Res_tb <= '1';
        En_tb  <= '1';
        D_tb   <= x"FFFF";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = x"0000")
            report "TB_Reg_16 failed: Reset did not clear Q to 0000"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb <= '0';
        En_tb  <= '1';
        D_tb   <= x"A55A";
        wait for 1 ns;
        assert (Q_tb = x"0000")
            report "TB_Reg_16 failed: Q changed before rising clock edge"
            severity error;

        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = x"A55A")
            report "TB_Reg_16 failed: Did not load A55A when En=1"
            severity error;

        wait until falling_edge(Clk_tb);
        En_tb <= '0';
        D_tb  <= x"1234";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = x"A55A")
            report "TB_Reg_16 failed: Value was overwritten while En=0"
            severity error;

        wait until falling_edge(Clk_tb);
        En_tb <= '1';
        D_tb  <= x"8001";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = x"8001")
            report "TB_Reg_16 failed: Did not load 8001 when En=1"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb <= '1';
        En_tb  <= '0';
        wait for 1 ns;
        assert (Q_tb = x"8001")
            report "TB_Reg_16 failed: Reset acted asynchronously instead of synchronously"
            severity error;

        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = x"0000")
            report "TB_Reg_16 failed: Synchronous reset did not clear Q"
            severity error;

        sim_done <= true;
        report "TB_Reg_16 completed successfully" severity note;
        wait;
    end process;

end Behavioral;
