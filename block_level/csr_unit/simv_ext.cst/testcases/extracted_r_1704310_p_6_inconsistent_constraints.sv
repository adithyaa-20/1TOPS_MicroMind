class c_1704310_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704310_6;
    c_1704310_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x01x10x10xz10xz1zx00zzx010111x0zzzzxzzxxxzzzzzxxzxzxxzxzxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
