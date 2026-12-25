library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Mux_16_8_to_1 is
end TB_Mux_16_8_to_1;

architecture Behavioral of TB_Mux_16_8_to_1 is

    component Mux_16_8_to_1
        Port (
            I0 : in  STD_LOGIC_VECTOR (15 downto 0);
            I1 : in  STD_LOGIC_VECTOR (15 downto 0);
            I2 : in  STD_LOGIC_VECTOR (15 downto 0);
            I3 : in  STD_LOGIC_VECTOR (15 downto 0);
            I4 : in  STD_LOGIC_VECTOR (15 downto 0);
            I5 : in  STD_LOGIC_VECTOR (15 downto 0);
            I6 : in  STD_LOGIC_VECTOR (15 downto 0);
            I7 : in  STD_LOGIC_VECTOR (15 downto 0);
            S  : in  STD_LOGIC_VECTOR (2 downto 0);
            Y  : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    signal I0_tb, I1_tb, I2_tb, I3_tb : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal I4_tb, I5_tb, I6_tb, I7_tb : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal S_tb                       : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Y_tb                       : STD_LOGIC_VECTOR (15 downto 0);

begin

    UUT : Mux_16_8_to_1
        port map (
            I0 => I0_tb,
            I1 => I1_tb,
            I2 => I2_tb,
            I3 => I3_tb,
            I4 => I4_tb,
            I5 => I5_tb,
            I6 => I6_tb,
            I7 => I7_tb,
            S  => S_tb,
            Y  => Y_tb
        );

    stim_proc : process
        type vec_array is array (0 to 7) of STD_LOGIC_VECTOR (15 downto 0);
        constant pat1 : vec_array := (
            x"1001", x"2002", x"3003", x"4004",
            x"5005", x"6006", x"7007", x"8008"
        );
        constant pat2 : vec_array := (
            x"AAAA", x"5555", x"00FF", x"FF00",
            x"CAFE", x"BEEF", x"8000", x"0001"
        );
    begin
        I0_tb <= pat1(0);
        I1_tb <= pat1(1);
        I2_tb <= pat1(2);
        I3_tb <= pat1(3);
        I4_tb <= pat1(4);
        I5_tb <= pat1(5);
        I6_tb <= pat1(6);
        I7_tb <= pat1(7);

        for idx in 0 to 7 loop
            S_tb <= std_logic_vector(to_unsigned(idx, 3));
            wait for 20 ns;
            assert (Y_tb = pat1(idx))
                report "TB_Mux_16_8_to_1 failed (pat1) for S=" & integer'image(idx)
                severity error;
        end loop;

        I0_tb <= pat2(0);
        I1_tb <= pat2(1);
        I2_tb <= pat2(2);
        I3_tb <= pat2(3);
        I4_tb <= pat2(4);
        I5_tb <= pat2(5);
        I6_tb <= pat2(6);
        I7_tb <= pat2(7);

        for idx in 0 to 7 loop
            S_tb <= std_logic_vector(to_unsigned(idx, 3));
            wait for 20 ns;
            assert (Y_tb = pat2(idx))
                report "TB_Mux_16_8_to_1 failed (pat2) for S=" & integer'image(idx)
                severity error;
        end loop;

        report "TB_Mux_16_8_to_1 completed successfully" severity note;
        wait;
    end process;

end Behavioral;
