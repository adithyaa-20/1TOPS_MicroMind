class c_1704695_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704695_6;
    c_1704695_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0xx1zzz0x1xzzzzx000z0011x110x0xxxxzxxzzzzzzxzxzzxxzxxxzxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
