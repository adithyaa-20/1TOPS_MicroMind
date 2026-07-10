class c_1702424_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702424_6;
    c_1702424_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1xx0zzx1xz0z010zxz011001zz00x1zzzzzxxxzzzxzxzxzxzxzzzzzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
