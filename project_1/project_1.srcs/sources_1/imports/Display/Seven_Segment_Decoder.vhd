library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Seven_Segment_Decoder is
    Port (
        Digit_In : in  STD_LOGIC_VECTOR (3 downto 0);
        Seg_Out  : out STD_LOGIC_VECTOR (6 downto 0)
    );
end Seven_Segment_Decoder;

architecture Behavioral of Seven_Segment_Decoder is
begin

    process (Digit_In)
    begin
        case Digit_In is
            when "0000" => Seg_Out <= "1000000";
            when "0001" => Seg_Out <= "1111001";
            when "0010" => Seg_Out <= "0100100";
            when "0011" => Seg_Out <= "0110000";
            when "0100" => Seg_Out <= "0011001";
            when "0101" => Seg_Out <= "0010010";
            when "0110" => Seg_Out <= "0000010";
            when "0111" => Seg_Out <= "1111000";
            when "1000" => Seg_Out <= "0000000";
            when "1001" => Seg_Out <= "0010000";
            when "1010" => Seg_Out <= "0111111";
            when others => Seg_Out <= "1111111";
        end case;
    end process;

end Behavioral;
