class c_1701100_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701100_6;
    c_1701100_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00xzz0xx1xxx1111z00x1z0z1xx111zzzxxxxxxzxxxxxzxxxxxzzxzzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
