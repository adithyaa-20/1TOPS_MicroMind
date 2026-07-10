class c_1704109_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704109_6;
    c_1704109_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0z1101z00z0zzx010z0xx1zxx0zx0zzzxxzxxzzxzxzzxxxzzzzzxzxzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
