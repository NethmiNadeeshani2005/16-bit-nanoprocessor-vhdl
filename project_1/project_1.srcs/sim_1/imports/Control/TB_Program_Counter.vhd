library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Program_Counter is
end TB_Program_Counter;

architecture Behavioral of TB_Program_Counter is

    component Program_Counter
        Port (
            D   : in  STD_LOGIC_VECTOR (2 downto 0);
            En  : in  STD_LOGIC;
            Clk : in  STD_LOGIC;
            Res : in  STD_LOGIC;
            Q   : out STD_LOGIC_VECTOR (2 downto 0)
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;

    signal D_tb     : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal En_tb    : STD_LOGIC := '0';
    signal Clk_tb   : STD_LOGIC := '0';
    signal Res_tb   : STD_LOGIC := '0';
    signal Q_tb     : STD_LOGIC_VECTOR (2 downto 0);
    signal sim_done : boolean := false;

begin

    UUT : Program_Counter
        port map (
            D   => D_tb,
            En  => En_tb,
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
        En_tb  <= '1';
        D_tb   <= "111";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = "000")
            report "TB_Program_Counter failed: Reset did not clear Q to 000"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb <= '0';
        En_tb  <= '1';
        D_tb   <= "001";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = "001")
            report "TB_Program_Counter failed: Did not load 001"
            severity error;

        wait until falling_edge(Clk_tb);
        D_tb <= "010";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = "010")
            report "TB_Program_Counter failed: Did not load 010"
            severity error;

        wait until falling_edge(Clk_tb);
        D_tb <= "111";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = "111")
            report "TB_Program_Counter failed: Did not load 111"
            severity error;

        wait until falling_edge(Clk_tb);
        En_tb <= '0';
        D_tb  <= "101";
        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = "111")
            report "TB_Program_Counter failed: PC did not hold during stall (En=0)"
            severity error;

        wait until falling_edge(Clk_tb);
        Res_tb <= '1';
        wait for 1 ns;
        assert (Q_tb = "111")
            report "TB_Program_Counter failed: Reset acted asynchronously"
            severity error;

        wait until rising_edge(Clk_tb);
        wait for 1 ns;
        assert (Q_tb = "000")
            report "TB_Program_Counter failed: Synchronous reset did not clear Q"
            severity error;

        sim_done <= true;
        report "TB_Program_Counter completed successfully" severity note;
        wait;
    end process;

end Behavioral;
