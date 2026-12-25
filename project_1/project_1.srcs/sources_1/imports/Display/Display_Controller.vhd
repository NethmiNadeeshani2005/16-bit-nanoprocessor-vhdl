library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Display_Controller is
    Generic (
        REFRESH_BIT : integer := 16
    );
    Port (
        Clk      : in  STD_LOGIC;
        Res      : in  STD_LOGIC;
        Value_In : in  STD_LOGIC_VECTOR (15 downto 0);
        Anode    : out STD_LOGIC_VECTOR (3 downto 0);
        Seg      : out STD_LOGIC_VECTOR (6 downto 0);
        Disp_Ovf : out STD_LOGIC
    );
end Display_Controller;

architecture Behavioral of Display_Controller is

    component Binary_to_BCD
        Port (
            Binary_In     : in  STD_LOGIC_VECTOR (15 downto 0);
            Is_Neg        : out STD_LOGIC;
            Ten_Thousands : out STD_LOGIC_VECTOR (3 downto 0);
            Thousands     : out STD_LOGIC_VECTOR (3 downto 0);
            Hundreds      : out STD_LOGIC_VECTOR (3 downto 0);
            Tens          : out STD_LOGIC_VECTOR (3 downto 0);
            Ones          : out STD_LOGIC_VECTOR (3 downto 0)
        );
    end component;

    component Seven_Segment_Decoder
        Port (
            Digit_In : in  STD_LOGIC_VECTOR (3 downto 0);
            Seg_Out  : out STD_LOGIC_VECTOR (6 downto 0)
        );
    end component;

    constant CODE_MINUS : STD_LOGIC_VECTOR (3 downto 0) := "1010";
    constant CODE_BLANK : STD_LOGIC_VECTOR (3 downto 0) := "1111";

    signal is_neg_s        : STD_LOGIC;
    signal ten_thousands_s : STD_LOGIC_VECTOR (3 downto 0);
    signal thousands_s     : STD_LOGIC_VECTOR (3 downto 0);
    signal hundreds_s      : STD_LOGIC_VECTOR (3 downto 0);
    signal tens_s          : STD_LOGIC_VECTOR (3 downto 0);
    signal ones_s          : STD_LOGIC_VECTOR (3 downto 0);

    signal d3, d2, d1, d0  : STD_LOGIC_VECTOR (3 downto 0);
    signal disp_ovf_s      : STD_LOGIC;
    signal refresh_cnt     : unsigned(REFRESH_BIT + 1 downto 0) := (others => '0');
    signal digit_sel       : STD_LOGIC_VECTOR (1 downto 0);
    signal active_digit    : STD_LOGIC_VECTOR (3 downto 0);

begin

    U_BCD : Binary_to_BCD
        port map (
            Binary_In     => Value_In,
            Is_Neg        => is_neg_s,
            Ten_Thousands => ten_thousands_s,
            Thousands     => thousands_s,
            Hundreds      => hundreds_s,
            Tens          => tens_s,
            Ones          => ones_s
        );

    process (is_neg_s, ten_thousands_s, thousands_s, hundreds_s, tens_s, ones_s)
    begin
        if (ten_thousands_s /= "0000") or (is_neg_s = '1' and thousands_s /= "0000") then
            disp_ovf_s <= '1';
            d3         <= CODE_MINUS;
            d2         <= CODE_MINUS;
            d1         <= CODE_MINUS;
            d0         <= CODE_MINUS;
        elsif is_neg_s = '1' then
            disp_ovf_s <= '0';
            d3         <= CODE_MINUS;
            d0         <= ones_s;
            if hundreds_s /= "0000" then
                d2 <= hundreds_s;
                d1 <= tens_s;
            elsif tens_s /= "0000" then
                d2 <= CODE_BLANK;
                d1 <= tens_s;
            else
                d2 <= CODE_BLANK;
                d1 <= CODE_BLANK;
            end if;
        else
            disp_ovf_s <= '0';
            d0         <= ones_s;
            if thousands_s /= "0000" then
                d3 <= thousands_s;
                d2 <= hundreds_s;
                d1 <= tens_s;
            elsif hundreds_s /= "0000" then
                d3 <= CODE_BLANK;
                d2 <= hundreds_s;
                d1 <= tens_s;
            elsif tens_s /= "0000" then
                d3 <= CODE_BLANK;
                d2 <= CODE_BLANK;
                d1 <= tens_s;
            else
                d3 <= CODE_BLANK;
                d2 <= CODE_BLANK;
                d1 <= CODE_BLANK;
            end if;
        end if;
    end process;

    Disp_Ovf <= disp_ovf_s;

    process (Clk)
    begin
        if rising_edge(Clk) then
            if Res = '1' then
                refresh_cnt <= (others => '0');
            else
                refresh_cnt <= refresh_cnt + 1;
            end if;
        end if;
    end process;

    digit_sel <= std_logic_vector(refresh_cnt(REFRESH_BIT + 1 downto REFRESH_BIT));

    process (digit_sel, d0, d1, d2, d3)
    begin
        case digit_sel is
            when "00" =>
                Anode        <= "1110";
                active_digit <= d0;
            when "01" =>
                Anode        <= "1101";
                active_digit <= d1;
            when "10" =>
                Anode        <= "1011";
                active_digit <= d2;
            when others =>
                Anode        <= "0111";
                active_digit <= d3;
        end case;
    end process;

    U_Seg_Dec : Seven_Segment_Decoder
        port map (
            Digit_In => active_digit,
            Seg_Out  => Seg
        );

end Behavioral;
