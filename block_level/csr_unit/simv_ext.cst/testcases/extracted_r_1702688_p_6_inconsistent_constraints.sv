class c_1702688_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702688_6;
    c_1702688_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzzx1zx010zzz001zxz111x00zz10zx1zzxzxzxzzxxxzxxzzxzxzxzzzxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
