class c_1702899_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702899_6;
    c_1702899_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zxzz0zx101xz11011xxx11z0zzx0zzzzzxxzxxxxzxzzxzxzzzxxzxxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
