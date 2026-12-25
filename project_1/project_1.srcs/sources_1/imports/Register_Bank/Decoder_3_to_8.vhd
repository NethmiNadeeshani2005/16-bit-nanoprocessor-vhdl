library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Decoder_3_to_8 is
    Port (
        I  : in  STD_LOGIC_VECTOR (2 downto 0);
        Y0 : out STD_LOGIC;
        Y1 : out STD_LOGIC;
        Y2 : out STD_LOGIC;
        Y3 : out STD_LOGIC;
        Y4 : out STD_LOGIC;
        Y5 : out STD_LOGIC;
        Y6 : out STD_LOGIC;
        Y7 : out STD_LOGIC
    );
end Decoder_3_to_8;

architecture Behavioral of Decoder_3_to_8 is

    signal I0P, I1P, I2P : STD_LOGIC;
    signal A0, A1, A2, A3 : STD_LOGIC;

begin

    I0P <= not I(0);
    I1P <= not I(1);
    I2P <= not I(2);

    A0 <= I1P and I2P;
    A1 <= I(1) and I2P;
    A2 <= I1P and I(2);
    A3 <= I(1) and I(2);

    Y0 <= A0 and I0P;
    Y1 <= A0 and I(0);
    Y2 <= A1 and I0P;
    Y3 <= A1 and I(0);
    Y4 <= A2 and I0P;
    Y5 <= A2 and I(0);
    Y6 <= A3 and I0P;
    Y7 <= A3 and I(0);

end Behavioral;
