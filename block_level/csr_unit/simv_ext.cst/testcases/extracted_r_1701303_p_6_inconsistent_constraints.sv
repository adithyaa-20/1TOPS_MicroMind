class c_1701303_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701303_6;
    c_1701303_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00z11xzz0zx10xx1zx0z01zz0z10z1zzzzzzzxxxxzxzxzxxzzxzxzzxxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
