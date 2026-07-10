class c_1700371_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700371_6;
    c_1700371_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zxzx11z10zx100xz1xx1x00z00x1zzxxzxzxxzzzxzzxxxzzxxzxzxzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
