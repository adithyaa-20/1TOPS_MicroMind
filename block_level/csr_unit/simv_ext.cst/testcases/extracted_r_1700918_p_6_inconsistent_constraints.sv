class c_1700918_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700918_6;
    c_1700918_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z11xzzzxxxx1xz100x1zz00x10xxz0zzxzxzzzxzzzzzxzzxxxxzxxxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
