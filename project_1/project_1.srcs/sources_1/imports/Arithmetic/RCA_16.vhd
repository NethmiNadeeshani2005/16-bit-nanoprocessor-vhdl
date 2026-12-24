library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RCA_16 is
    Port (
        A        : in  STD_LOGIC_VECTOR (15 downto 0);
        B        : in  STD_LOGIC_VECTOR (15 downto 0);
        C_in     : in  STD_LOGIC;
        S        : out STD_LOGIC_VECTOR (15 downto 0);
        C_out    : out STD_LOGIC;
        Overflow : out STD_LOGIC
    );
end RCA_16;

architecture Behavioral of RCA_16 is

    component FA
        Port (
            A     : in  STD_LOGIC;
            B     : in  STD_LOGIC;
            C_in  : in  STD_LOGIC;
            S     : out STD_LOGIC;
            C_out : out STD_LOGIC
        );
    end component;

    signal C : STD_LOGIC_VECTOR (16 downto 0);

begin

    C(0) <= C_in;

    gen_fa : for i in 0 to 15 generate
        FA_i : FA
            port map (
                A     => A(i),
                B     => B(i),
                C_in  => C(i),
                S     => S(i),
                C_out => C(i + 1)
            );
    end generate;

    C_out    <= C(16);
    Overflow <= C(15) xor C(16);

end Behavioral;
