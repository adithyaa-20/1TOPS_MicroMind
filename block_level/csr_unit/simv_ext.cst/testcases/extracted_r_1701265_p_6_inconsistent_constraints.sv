class c_1701265_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701265_6;
    c_1701265_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1z01z1110z1x00011x0x0z1z0x0zzzxxxzzzxzxxzzxzxzzxzxxzxxzxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
