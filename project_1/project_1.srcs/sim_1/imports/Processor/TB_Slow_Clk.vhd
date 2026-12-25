library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Slow_Clk is
end TB_Slow_Clk;

architecture Behavioral of TB_Slow_Clk is

    component Slow_Clk
        Generic (
            DIV_MAX : integer := 1
        );
        Port (
            Clk_in  : in  STD_LOGIC;
            Clk_out : out STD_LOGIC
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;

    signal Clk_in_tb   : STD_LOGIC := '0';
    signal Clk_out_byp : STD_LOGIC;
    signal Clk_out_div : STD_LOGIC;
    signal sim_done    : boolean := false;

begin

    UUT_Bypass : Slow_Clk
        generic map (DIV_MAX => 1)
        port map (Clk_in => Clk_in_tb, Clk_out => Clk_out_byp);

    UUT_Div4 : Slow_Clk
        generic map (DIV_MAX => 4)
        port map (Clk_in => Clk_in_tb, Clk_out => Clk_out_div);

    clk_proc : process
    begin
        while not sim_done loop
            Clk_in_tb <= '0';
            wait for CLK_PERIOD / 2;
            Clk_in_tb <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stim_proc : process
    begin
        wait for 1 ns;
        assert (Clk_out_byp = Clk_in_tb and Clk_out_div = '0')
            report "TB_Slow_Clk failed: Initial state mismatch"
            severity error;

        for cyc in 1 to 4 loop
            wait until rising_edge(Clk_in_tb);
        end loop;
        wait for 1 ns;
        assert (Clk_out_div = '1')
            report "TB_Slow_Clk failed: Divided clock did not toggle high after 4 cycles"
            severity error;

        for cyc in 1 to 4 loop
            wait until rising_edge(Clk_in_tb);
        end loop;
        wait for 1 ns;
        assert (Clk_out_div = '0')
            report "TB_Slow_Clk failed: Divided clock did not toggle low after 8 cycles"
            severity error;

        sim_done <= true;
        report "TB_Slow_Clk completed successfully" severity note;
        wait;
    end process;

end Behavioral;
