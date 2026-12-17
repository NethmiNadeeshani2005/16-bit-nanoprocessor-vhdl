library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_FA is
end TB_FA;

architecture Behavioral of TB_FA is

    component FA
        Port (
            A     : in  STD_LOGIC;
            B     : in  STD_LOGIC;
            C_in  : in  STD_LOGIC;
            S     : out STD_LOGIC;
            C_out : out STD_LOGIC
        );
    end component;

    signal A_tb     : STD_LOGIC := '0';
    signal B_tb     : STD_LOGIC := '0';
    signal C_in_tb  : STD_LOGIC := '0';
    signal S_tb     : STD_LOGIC;
    signal C_out_tb : STD_LOGIC;

begin

    UUT : FA
        port map (
            A     => A_tb,
            B     => B_tb,
            C_in  => C_in_tb,
            S     => S_tb,
            C_out => C_out_tb
        );

    stim_proc : process
        variable inputs : unsigned(2 downto 0);
        variable sum    : unsigned(1 downto 0);
    begin
        for i in 0 to 7 loop
            inputs  := to_unsigned(i, 3);
            A_tb    <= inputs(2);
            B_tb    <= inputs(1);
            C_in_tb <= inputs(0);
            wait for 20 ns;

            sum := resize(inputs(2 downto 2), 2) +
                   resize(inputs(1 downto 1), 2) +
                   resize(inputs(0 downto 0), 2);
            assert (S_tb = sum(0) and C_out_tb = sum(1))
                report "TB_FA failed for A=" & std_logic'image(A_tb) &
                       " B=" & std_logic'image(B_tb) &
                       " C_in=" & std_logic'image(C_in_tb)
                severity error;
        end loop;

        report "TB_FA completed successfully" severity note;
        wait;
    end process;

end Behavioral;
