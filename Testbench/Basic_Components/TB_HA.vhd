library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_HA is
end TB_HA;

architecture Behavioral of TB_HA is

    component HA
        Port (
            A : in  STD_LOGIC;
            B : in  STD_LOGIC;
            S : out STD_LOGIC;
            C : out STD_LOGIC
        );
    end component;

    signal A_tb : STD_LOGIC := '0';
    signal B_tb : STD_LOGIC := '0';
    signal S_tb : STD_LOGIC;
    signal C_tb : STD_LOGIC;

begin

    UUT : HA
        port map (
            A => A_tb,
            B => B_tb,
            S => S_tb,
            C => C_tb
        );

    stim_proc : process
    begin
        A_tb <= '0';
        B_tb <= '0';
        wait for 20 ns;

        A_tb <= '0';
        B_tb <= '1';
        wait for 20 ns;

        A_tb <= '1';
        B_tb <= '0';
        wait for 20 ns;

        A_tb <= '1';
        B_tb <= '1';
        wait for 20 ns;

        wait;
    end process;

end Behavioral;
