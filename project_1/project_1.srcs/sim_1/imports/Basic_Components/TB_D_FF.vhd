library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_D_FF is
end TB_D_FF;

architecture Behavioral of TB_D_FF is

    component D_FF
        Port (
            D   : in  STD_LOGIC;
            Clk : in  STD_LOGIC;
            Res : in  STD_LOGIC;
            Q   : out STD_LOGIC
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;

    signal D_tb     : STD_LOGIC := '0';
    signal Clk_tb   : STD_LOGIC := '0';
    signal Res_tb   : STD_LOGIC := '0';
    signal Q_tb     : STD_LOGIC;
    signal sim_done : boolean   := false;

begin

    UUT : D_FF
        port map (
            D   => D_tb,
            Clk => Clk_tb,
            Res => Res_tb,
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
        D_tb   <= '1';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = '0')
            report "TB_D_FF failed: Reset did not force Q to 0 when D=1"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb <= '0';
        D_tb   <= '1';
        wait for 100 ns;
        assert (Q_tb = '0')
            report "TB_D_FF failed: Q changed before rising clock edge"
            severity error;

        wait until rising_edge(Clk_tb);
        wait for 100 ns;
        assert (Q_tb = '1')
            report "TB_D_FF failed: Q did not capture D=1 on rising edge"
            severity error;

        wait until falling_edge(Clk_tb);
        D_tb <= '0';
        wait until rising_edge(Clk_tb);
        wait for 100 ns;
        assert (Q_tb = '0')
            report "TB_D_FF failed: Q did not capture D=0 on rising edge"
            severity error;

        wait until falling_edge(Clk_tb);
        D_tb <= '1';
        wait until rising_edge(Clk_tb);
        wait for 100 ns;
        assert (Q_tb = '1')
            report "TB_D_FF failed: Q did not return to 1 on rising edge"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb <= '1';
        D_tb   <= '1';
        wait for 100 ns;
        assert (Q_tb = '1')
            report "TB_D_FF failed: Reset acted asynchronously instead of synchronously"
            severity error;

        wait until rising_edge(Clk_tb);
        wait for 100 ns;
        assert (Q_tb = '0')
            report "TB_D_FF failed: Synchronous reset did not clear Q to 0"
            severity error;

        sim_done <= true;
        report "TB_D_FF completed successfully" severity note;
        wait;
    end process;

end Behavioral;
