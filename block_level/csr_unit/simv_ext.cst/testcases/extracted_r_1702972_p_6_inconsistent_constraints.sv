class c_1702972_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702972_6;
    c_1702972_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz10zz010zzxzz011z0xz1zzx0z01zxxxxzzzzxzzxzzxzzxxzxzxxzxzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
