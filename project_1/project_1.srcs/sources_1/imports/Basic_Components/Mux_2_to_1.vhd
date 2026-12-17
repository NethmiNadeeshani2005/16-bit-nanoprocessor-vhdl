library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Mux_2_to_1 is
    Port (
        I0 : in  STD_LOGIC;
        I1 : in  STD_LOGIC;
        S  : in  STD_LOGIC;
        Y  : out STD_LOGIC
    );
end Mux_2_to_1;

architecture Behavioral of Mux_2_to_1 is
begin
    Y <= I0 when S = '0' else I1;
end Behavioral;
