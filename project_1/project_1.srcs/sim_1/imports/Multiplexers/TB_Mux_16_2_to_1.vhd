library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Mux_16_2_to_1 is
end TB_Mux_16_2_to_1;

architecture Behavioral of TB_Mux_16_2_to_1 is

    component Mux_16_2_to_1
        Port (
            I0 : in  STD_LOGIC_VECTOR (15 downto 0);
            I1 : in  STD_LOGIC_VECTOR (15 downto 0);
            S  : in  STD_LOGIC;
            Y  : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    signal I0_tb : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal I1_tb : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal S_tb  : STD_LOGIC := '0';
    signal Y_tb  : STD_LOGIC_VECTOR (15 downto 0);

begin

    UUT : Mux_16_2_to_1
        port map (
            I0 => I0_tb,
            I1 => I1_tb,
            S  => S_tb,
            Y  => Y_tb
        );

    stim_proc : process
        procedure check_case (
            i0_val  : STD_LOGIC_VECTOR (15 downto 0);
            i1_val  : STD_LOGIC_VECTOR (15 downto 0);
            s_val   : STD_LOGIC;
            exp_y   : STD_LOGIC_VECTOR (15 downto 0);
            label_s : string
        ) is
        begin
            I0_tb <= i0_val;
            I1_tb <= i1_val;
            S_tb  <= s_val;
            wait for 20 ns;
            assert (Y_tb = exp_y)
                report "TB_Mux_16_2_to_1 failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case(x"0000", x"FFFF", '0', x"0000", "S=0 all zeros vs ones");
        check_case(x"0000", x"FFFF", '1', x"FFFF", "S=1 all zeros vs ones");
        check_case(x"AAAA", x"5555", '0', x"AAAA", "S=0 alternating bits");
        check_case(x"AAAA", x"5555", '1', x"5555", "S=1 alternating bits");
        check_case(x"1234", x"ABCD", '0', x"1234", "S=0 arbitrary values");
        check_case(x"1234", x"ABCD", '1', x"ABCD", "S=1 arbitrary values");
        check_case(x"8000", x"0001", '0', x"8000", "S=0 MSB vs LSB");
        check_case(x"8000", x"0001", '1', x"0001", "S=1 MSB vs LSB");

        report "TB_Mux_16_2_to_1 completed successfully" severity note;
        wait;
    end process;

end Behavioral;
