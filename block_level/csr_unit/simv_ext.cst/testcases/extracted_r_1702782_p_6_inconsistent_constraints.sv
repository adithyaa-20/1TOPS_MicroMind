class c_1702782_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702782_6;
    c_1702782_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10z0xz11zzzzzxxx0z0z10xz1x00z0zzzzxxzxzzxzzxzzxxxzxzzzzzzxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
