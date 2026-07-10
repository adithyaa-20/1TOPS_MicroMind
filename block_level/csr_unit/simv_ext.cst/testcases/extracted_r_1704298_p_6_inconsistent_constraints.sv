class c_1704298_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704298_6;
    c_1704298_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xz0xz01zz00x0zzz1z11xz0zz1zxz01zxzzzxzxxzzzxzxxzzzzxxxxxzzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
