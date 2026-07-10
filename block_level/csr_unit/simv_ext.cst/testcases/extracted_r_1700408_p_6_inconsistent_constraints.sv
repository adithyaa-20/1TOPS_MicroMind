class c_1700408_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700408_6;
    c_1700408_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xxxx1x1xz101xxx001z0zzz00zz0xxxxzzzzxzxzzzxxzxzzzzzxxzzxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
