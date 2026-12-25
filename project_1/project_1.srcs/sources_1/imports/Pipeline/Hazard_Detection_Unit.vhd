library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Hazard_Detection_Unit is
    Port (
        Branch_Taken : in  STD_LOGIC;
        Jump_Taken   : in  STD_LOGIC;
        Stall_Req    : in  STD_LOGIC;
        PC_En        : out STD_LOGIC;
        IF_ID_En     : out STD_LOGIC;
        IF_ID_Flush  : out STD_LOGIC;
        ID_EX_En     : out STD_LOGIC;
        ID_EX_Flush  : out STD_LOGIC
    );
end Hazard_Detection_Unit;

architecture Behavioral of Hazard_Detection_Unit is
begin

    process (Branch_Taken, Jump_Taken, Stall_Req)
    begin
        if Stall_Req = '1' then
            PC_En       <= '0';
            IF_ID_En    <= '0';
            IF_ID_Flush <= '0';
            ID_EX_En    <= '1';
            ID_EX_Flush <= '1';
        elsif Branch_Taken = '1' or Jump_Taken = '1' then
            PC_En       <= '1';
            IF_ID_En    <= '1';
            IF_ID_Flush <= '1';
            ID_EX_En    <= '1';
            ID_EX_Flush <= '1';
        else
            PC_En       <= '1';
            IF_ID_En    <= '1';
            IF_ID_Flush <= '0';
            ID_EX_En    <= '1';
            ID_EX_Flush <= '0';
        end if;
    end process;

end Behavioral;
