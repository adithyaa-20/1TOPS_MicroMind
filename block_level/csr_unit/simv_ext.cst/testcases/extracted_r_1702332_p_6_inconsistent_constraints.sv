class c_1702332_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702332_6;
    c_1702332_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01zxz0zzx000z11x0z0zzz001xz1111zxxxxxzxzxzzzzxxzxzxxzxxxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
