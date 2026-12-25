library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Mux_16_8_to_1 is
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
end Mux_16_8_to_1;

architecture Behavioral of Mux_16_8_to_1 is

    component Mux_16_2_to_1
        Port (
            I0 : in  STD_LOGIC_VECTOR (15 downto 0);
            I1 : in  STD_LOGIC_VECTOR (15 downto 0);
            S  : in  STD_LOGIC;
            Y  : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    signal Y0, Y1, Y2, Y3, Y4, Y5 : STD_LOGIC_VECTOR (15 downto 0);

begin

    M0 : Mux_16_2_to_1 port map (I0 => I0, I1 => I1, S => S(0), Y => Y0);
    M1 : Mux_16_2_to_1 port map (I0 => I2, I1 => I3, S => S(0), Y => Y1);
    M2 : Mux_16_2_to_1 port map (I0 => I4, I1 => I5, S => S(0), Y => Y2);
    M3 : Mux_16_2_to_1 port map (I0 => I6, I1 => I7, S => S(0), Y => Y3);

    M4 : Mux_16_2_to_1 port map (I0 => Y0, I1 => Y1, S => S(1), Y => Y4);
    M5 : Mux_16_2_to_1 port map (I0 => Y2, I1 => Y3, S => S(1), Y => Y5);

    M6 : Mux_16_2_to_1 port map (I0 => Y4, I1 => Y5, S => S(2), Y => Y);

end Behavioral;
