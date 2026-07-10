class c_1700390_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700390_6;
    c_1700390_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11z1z1z0x11x00xx1x01z01110z0x1zzxzxzxxzzzxzzzzzxzzxzxxxzxxxzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
