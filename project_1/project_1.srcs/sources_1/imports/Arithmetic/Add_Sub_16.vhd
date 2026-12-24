library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Add_Sub_16 is
    Port (
        Control  : in  STD_LOGIC;
        A        : in  STD_LOGIC_VECTOR (15 downto 0);
        B        : in  STD_LOGIC_VECTOR (15 downto 0);
        S        : out STD_LOGIC_VECTOR (15 downto 0);
        Carry    : out STD_LOGIC;
        Overflow : out STD_LOGIC;
        Zero     : out STD_LOGIC;
        Negative : out STD_LOGIC
    );
end Add_Sub_16;

architecture Behavioral of Add_Sub_16 is

    component RCA_16
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            C_in     : in  STD_LOGIC;
            S        : out STD_LOGIC_VECTOR (15 downto 0);
            C_out    : out STD_LOGIC;
            Overflow : out STD_LOGIC
        );
    end component;

    signal B_mod : STD_LOGIC_VECTOR (15 downto 0);
    signal S_int : STD_LOGIC_VECTOR (15 downto 0);

begin

    gen_b_mod : for i in 0 to 15 generate
        B_mod(i) <= B(i) xor Control;
    end generate;

    U_RCA_16 : RCA_16
        port map (
            A        => A,
            B        => B_mod,
            C_in     => Control,
            S        => S_int,
            C_out    => Carry,
            Overflow => Overflow
        );

    S        <= S_int;
    Negative <= S_int(15);
    Zero     <= '1' when S_int = x"0000" else '0';

end Behavioral;
