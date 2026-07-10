class c_1702545_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702545_6;
    c_1702545_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11z111xx11z1zx00zx111zzx1zx1101xzxzzzzxxxxzxzxxxxzzzxzzxzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
