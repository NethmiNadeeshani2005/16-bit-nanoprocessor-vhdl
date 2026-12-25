library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Seven_Segment_Decoder is
end TB_Seven_Segment_Decoder;

architecture Behavioral of TB_Seven_Segment_Decoder is

    component Seven_Segment_Decoder
        Port (
            Digit_In : in  STD_LOGIC_VECTOR (3 downto 0);
            Seg_Out  : out STD_LOGIC_VECTOR (6 downto 0)
        );
    end component;

    signal Digit_In_tb : STD_LOGIC_VECTOR (3 downto 0) := "0000";
    signal Seg_Out_tb  : STD_LOGIC_VECTOR (6 downto 0);

begin

    UUT : Seven_Segment_Decoder
        port map (
            Digit_In => Digit_In_tb,
            Seg_Out  => Seg_Out_tb
        );

    stim_proc : process
        procedure check_seg (
            dig     : STD_LOGIC_VECTOR (3 downto 0);
            exp_seg : STD_LOGIC_VECTOR (6 downto 0);
            label_s : string
        ) is
        begin
            Digit_In_tb <= dig;
            wait for 20 ns;
            assert (Seg_Out_tb = exp_seg)
                report "TB_Seven_Segment_Decoder failed: " & label_s
                severity error;
        end procedure;
    begin
        check_seg("0000", "1000000", "0");
        check_seg("0001", "1111001", "1");
        check_seg("0010", "0100100", "2");
        check_seg("0011", "0110000", "3");
        check_seg("0100", "0011001", "4");
        check_seg("0101", "0010010", "5");
        check_seg("0110", "0000010", "6");
        check_seg("0111", "1111000", "7");
        check_seg("1000", "0000000", "8");
        check_seg("1001", "0010000", "9");
        check_seg("1010", "0111111", "minus sign");
        check_seg("1111", "1111111", "blank");

        report "TB_Seven_Segment_Decoder completed successfully" severity note;
        wait;
    end process;

end Behavioral;
