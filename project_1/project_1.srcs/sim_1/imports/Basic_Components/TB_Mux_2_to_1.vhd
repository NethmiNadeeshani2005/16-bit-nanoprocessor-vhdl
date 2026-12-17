library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Mux_2_to_1 is
end TB_Mux_2_to_1;

architecture Behavioral of TB_Mux_2_to_1 is

    component Mux_2_to_1
        Port (
            I0 : in  STD_LOGIC;
            I1 : in  STD_LOGIC;
            S  : in  STD_LOGIC;
            Y  : out STD_LOGIC
        );
    end component;

    signal I0_tb : STD_LOGIC := '0';
    signal I1_tb : STD_LOGIC := '0';
    signal S_tb  : STD_LOGIC := '0';
    signal Y_tb  : STD_LOGIC;

begin

    UUT : Mux_2_to_1
        port map (
            I0 => I0_tb,
            I1 => I1_tb,
            S  => S_tb,
            Y  => Y_tb
        );

    stim_proc : process
        variable inputs   : unsigned(2 downto 0);
        variable expected : STD_LOGIC;
    begin
        for i in 0 to 7 loop
            inputs := to_unsigned(i, 3);
            S_tb   <= inputs(2);
            I1_tb  <= inputs(1);
            I0_tb  <= inputs(0);
            wait for 20 ns;

            if S_tb = '0' then
                expected := I0_tb;
            else
                expected := I1_tb;
            end if;

            assert (Y_tb = expected)
                report "TB_Mux_2_to_1 failed for S=" & std_logic'image(S_tb) &
                       " I1=" & std_logic'image(I1_tb) &
                       " I0=" & std_logic'image(I0_tb)
                severity error;
        end loop;

        report "TB_Mux_2_to_1 completed successfully" severity note;
        wait;
    end process;

end Behavioral;
