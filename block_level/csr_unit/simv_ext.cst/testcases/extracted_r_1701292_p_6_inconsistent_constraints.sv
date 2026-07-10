class c_1701292_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701292_6;
    c_1701292_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1zzzx1zxzx1z1x000z0101z1xz0xxzxzxzxzxzzxxxzzxxxxzxxxxzxxzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
