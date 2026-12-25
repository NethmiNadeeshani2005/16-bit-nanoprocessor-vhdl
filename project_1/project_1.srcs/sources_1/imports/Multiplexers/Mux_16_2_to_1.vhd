library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Mux_16_2_to_1 is
    Port (
        I0 : in  STD_LOGIC_VECTOR (15 downto 0);
        I1 : in  STD_LOGIC_VECTOR (15 downto 0);
        S  : in  STD_LOGIC;
        Y  : out STD_LOGIC_VECTOR (15 downto 0)
    );
end Mux_16_2_to_1;

architecture Behavioral of Mux_16_2_to_1 is

    component Mux_2_to_1
        Port (
            I0 : in  STD_LOGIC;
            I1 : in  STD_LOGIC;
            S  : in  STD_LOGIC;
            Y  : out STD_LOGIC
        );
    end component;

begin

    gen_mux_bits : for i in 0 to 15 generate
        U_Mux : Mux_2_to_1
            port map (
                I0 => I0(i),
                I1 => I1(i),
                S  => S,
                Y  => Y(i)
            );
    end generate;

end Behavioral;
