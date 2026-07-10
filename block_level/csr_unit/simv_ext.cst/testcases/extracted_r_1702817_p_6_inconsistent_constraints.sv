class c_1702817_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702817_6;
    c_1702817_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz001x111zxzzxzx1z0z1110xx1zx101zxzxzxxxzxzxxxxxzzzxxxxzxxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
