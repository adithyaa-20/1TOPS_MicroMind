class c_1700769_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700769_6;
    c_1700769_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx10z100z1zx1x10z01z1z1x00x0xzzxzzzxxzxxzzxzxxxzxxxzzxxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
