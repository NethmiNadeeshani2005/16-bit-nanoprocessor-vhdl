library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Divider_16 is
    Port (
        A        : in  STD_LOGIC_VECTOR (15 downto 0);
        B        : in  STD_LOGIC_VECTOR (15 downto 0);
        Q        : out STD_LOGIC_VECTOR (15 downto 0);
        Overflow : out STD_LOGIC;
        Zero     : out STD_LOGIC;
        Negative : out STD_LOGIC;
        Div_Zero : out STD_LOGIC
    );
end Divider_16;

architecture Behavioral of Divider_16 is
begin

    process (A, B)
        variable a_s : signed(15 downto 0);
        variable b_s : signed(15 downto 0);
        variable q_s : signed(15 downto 0);
    begin
        a_s := signed(A);
        b_s := signed(B);

        if b_s = 0 then
            Q        <= (others => '0');
            Div_Zero <= '1';
            Overflow <= '0';
            Zero     <= '0';
            Negative <= '0';
        elsif (A = x"8000") and (B = x"FFFF") then
            Q        <= x"8000";
            Div_Zero <= '0';
            Overflow <= '1';
            Zero     <= '0';
            Negative <= '1';
        else
            q_s      := a_s / b_s;
            Q        <= std_logic_vector(q_s);
            Div_Zero <= '0';
            Overflow <= '0';
            Negative <= q_s(15);

            if q_s = 0 then
                Zero <= '1';
            else
                Zero <= '0';
            end if;
        end if;
    end process;

end Behavioral;
