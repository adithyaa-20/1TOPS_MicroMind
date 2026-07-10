class c_1701743_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701743_6;
    c_1701743_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz0zxzzz010zz00xxzz0x1zzz001zz1zzxxzxzxzzxzxxzxxxxzxzzzzxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
