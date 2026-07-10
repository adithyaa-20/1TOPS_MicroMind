class c_1704347_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704347_6;
    c_1704347_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1xxzxx01z0x11zxx10xx0zxz1z0xxxzxxxzzxxzzzxzxzzxzxzxzzxxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
