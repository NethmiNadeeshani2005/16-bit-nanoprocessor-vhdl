library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Multiplier_16 is
    Port (
        A        : in  STD_LOGIC_VECTOR (15 downto 0);
        B        : in  STD_LOGIC_VECTOR (15 downto 0);
        P        : out STD_LOGIC_VECTOR (15 downto 0);
        Overflow : out STD_LOGIC;
        Zero     : out STD_LOGIC;
        Negative : out STD_LOGIC
    );
end Multiplier_16;

architecture Behavioral of Multiplier_16 is
begin

    process (A, B)
        variable a_s       : signed(15 downto 0);
        variable b_s       : signed(15 downto 0);
        variable product_v : signed(31 downto 0);
        variable result_v  : signed(15 downto 0);
    begin
        a_s       := signed(A);
        b_s       := signed(B);
        product_v := a_s * b_s;
        result_v  := product_v(31) & product_v(14 downto 0);

        P        <= std_logic_vector(result_v);
        Negative <= result_v(15);

        if result_v = 0 then
            Zero <= '1';
        else
            Zero <= '0';
        end if;

        if resize(product_v(15 downto 0), 32) /= product_v then
            Overflow <= '1';
        else
            Overflow <= '0';
        end if;
    end process;

end Behavioral;
