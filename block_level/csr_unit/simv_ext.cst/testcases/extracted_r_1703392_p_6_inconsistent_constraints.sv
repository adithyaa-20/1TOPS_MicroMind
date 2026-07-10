class c_1703392_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703392_6;
    c_1703392_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z0z1xzxx0x10xz0z00z0z10x0xzzx0xzxxxxzxxxzxxxxzxxzxzxxxxxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
