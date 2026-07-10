class c_1703346_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703346_6;
    c_1703346_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx00xxxzz0z10x10zxxxz10zzxxx00x0zzxxxxzzxzxxzzzxxxzzzxzzzzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
