class c_1701077_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701077_6;
    c_1701077_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x0xxzx00011xz1zxzx1z000z01z1zzxxxxxxxxxzxxzzxzzzxxzxxxzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
