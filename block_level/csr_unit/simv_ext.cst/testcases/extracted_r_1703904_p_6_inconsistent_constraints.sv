class c_1703904_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703904_6;
    c_1703904_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "001z101zz0zx00z1xx10z01xz0z0z0x0zzzzxxxxxzzxxxzxzzxxxzxzzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
