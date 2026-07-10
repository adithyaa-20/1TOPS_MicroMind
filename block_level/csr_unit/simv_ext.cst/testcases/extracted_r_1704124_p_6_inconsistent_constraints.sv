class c_1704124_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704124_6;
    c_1704124_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xz100x01zzz0xx1101z0z010z11z01zxzxzxxzxzzxxzxxxzzxxzzzzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
