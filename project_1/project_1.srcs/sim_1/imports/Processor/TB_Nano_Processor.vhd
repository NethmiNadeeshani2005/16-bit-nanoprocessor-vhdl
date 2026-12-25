library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Nano_Processor is
end TB_Nano_Processor;

architecture Behavioral of TB_Nano_Processor is

    component Nano_Processor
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
    end component;

    constant CLK_PERIOD : time := 10 ns;

    signal Clk_tb      : STD_LOGIC := '0';
    signal Reset_tb    : STD_LOGIC := '0';
    signal Answer_tb   : STD_LOGIC_VECTOR (15 downto 0);
    signal Zero_tb     : STD_LOGIC;
    signal Negative_tb : STD_LOGIC;
    signal Overflow_tb : STD_LOGIC;
    signal Carry_tb    : STD_LOGIC;
    signal Div_Zero_tb : STD_LOGIC;
    signal sim_done    : boolean := false;

begin

    UUT : Nano_Processor
        generic map (
            CLK_DIV => 1
        )
        port map (
            Clk      => Clk_tb,
            Reset    => Reset_tb,
            Answer   => Answer_tb,
            Zero     => Zero_tb,
            Negative => Negative_tb,
            Overflow => Overflow_tb,
            Carry    => Carry_tb,
            Div_Zero => Div_Zero_tb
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
        Reset_tb <= '1';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Answer_tb = x"0000" and Zero_tb = '0' and Negative_tb = '0' and
                Overflow_tb = '0' and Carry_tb = '0' and Div_Zero_tb = '0')
            report "TB_Nano_Processor failed: Reset state mismatch"
            severity error;

        wait until falling_edge(Clk_tb);
        Reset_tb <= '0';

        for cyc in 1 to 8 loop
            wait until rising_edge(Clk_tb);
        end loop;
        wait for 1 ns;
        assert (Answer_tb = x"0002" and Carry_tb = '1' and Zero_tb = '0' and
                Negative_tb = '0' and Overflow_tb = '0' and Div_Zero_tb = '0')
            report "TB_Nano_Processor failed: Expected SUB R7 = 2 after cycle 8"
            severity error;

        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Answer_tb = x"000A" and Carry_tb = '0' and Zero_tb = '0' and
                Negative_tb = '0' and Overflow_tb = '0' and Div_Zero_tb = '0')
            report "TB_Nano_Processor failed: Expected forwarded ADD R7 = 10 after cycle 9"
            severity error;

        for cyc in 1 to 6 loop
            wait until rising_edge(Clk_tb);
            wait for 1 ns;
            assert (Answer_tb = x"000A" and Carry_tb = '0' and Zero_tb = '0' and
                    Negative_tb = '0' and Overflow_tb = '0' and Div_Zero_tb = '0')
                report "TB_Nano_Processor failed: JMP 7 loop altered Answer or flags"
                severity error;
        end loop;

        wait until falling_edge(Clk_tb);
        Reset_tb <= '1';
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Answer_tb = x"0000" and Zero_tb = '0' and Carry_tb = '0')
            report "TB_Nano_Processor failed: Final reset did not clear processor"
            severity error;

        sim_done <= true;
        report "TB_Nano_Processor completed successfully" severity note;
        wait;
    end process;

end Behavioral;
