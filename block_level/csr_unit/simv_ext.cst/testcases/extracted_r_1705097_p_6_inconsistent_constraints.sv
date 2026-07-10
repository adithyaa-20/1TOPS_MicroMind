class c_1705097_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705097_6;
    c_1705097_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10001xxz0zzxxx110z111100x0zz1z0zzzzzzzxxxxzxzzxzxxzzxxxzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
