library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Binary_to_BCD is
    Port (
        Binary_In     : in  STD_LOGIC_VECTOR (15 downto 0);
        Is_Neg        : out STD_LOGIC;
        Ten_Thousands : out STD_LOGIC_VECTOR (3 downto 0);
        Thousands     : out STD_LOGIC_VECTOR (3 downto 0);
        Hundreds      : out STD_LOGIC_VECTOR (3 downto 0);
        Tens          : out STD_LOGIC_VECTOR (3 downto 0);
        Ones          : out STD_LOGIC_VECTOR (3 downto 0)
    );
end Binary_to_BCD;

architecture Behavioral of Binary_to_BCD is
begin

    process (Binary_In)
        variable mag_u     : unsigned(15 downto 0);
        variable shift_reg : unsigned(35 downto 0);
    begin
        if Binary_In(15) = '1' then
            Is_Neg <= '1';
            mag_u  := unsigned(not Binary_In) + 1;
        else
            Is_Neg <= '0';
            mag_u  := unsigned(Binary_In);
        end if;

        shift_reg              := (others => '0');
        shift_reg(15 downto 0) := mag_u;

        for i in 0 to 15 loop
            if shift_reg(19 downto 16) >= 5 then
                shift_reg(19 downto 16) := shift_reg(19 downto 16) + 3;
            end if;
            if shift_reg(23 downto 20) >= 5 then
                shift_reg(23 downto 20) := shift_reg(23 downto 20) + 3;
            end if;
            if shift_reg(27 downto 24) >= 5 then
                shift_reg(27 downto 24) := shift_reg(27 downto 24) + 3;
            end if;
            if shift_reg(31 downto 28) >= 5 then
                shift_reg(31 downto 28) := shift_reg(31 downto 28) + 3;
            end if;
            if shift_reg(35 downto 32) >= 5 then
                shift_reg(35 downto 32) := shift_reg(35 downto 32) + 3;
            end if;

            shift_reg := shift_reg(34 downto 0) & '0';
        end loop;

        Ones          <= std_logic_vector(shift_reg(19 downto 16));
        Tens          <= std_logic_vector(shift_reg(23 downto 20));
        Hundreds      <= std_logic_vector(shift_reg(27 downto 24));
        Thousands     <= std_logic_vector(shift_reg(31 downto 28));
        Ten_Thousands <= std_logic_vector(shift_reg(35 downto 32));
    end process;

end Behavioral;
