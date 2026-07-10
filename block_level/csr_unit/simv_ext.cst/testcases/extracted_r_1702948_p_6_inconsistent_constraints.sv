class c_1702948_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702948_6;
    c_1702948_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x10z0z111011z0x1zxxxzxzxz0zzx1zxzzxxxxzxzxzzzxzxzxxzzxzzxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
