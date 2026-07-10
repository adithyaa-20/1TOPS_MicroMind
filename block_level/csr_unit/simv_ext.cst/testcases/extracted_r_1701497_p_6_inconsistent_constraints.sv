class c_1701497_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701497_6;
    c_1701497_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101z00xxz00xz1xx00x1z10xzz101111zxxzzxzzxzxxxzzxzzzxzxzxxxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
