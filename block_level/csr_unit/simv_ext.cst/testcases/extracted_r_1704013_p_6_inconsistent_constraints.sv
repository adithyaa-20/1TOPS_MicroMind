class c_1704013_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704013_6;
    c_1704013_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00000x0xzxx0zzx1xxxx1xzz0x10x1z1xzzzzxzxxxzxzzzxzxxxzxxxxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
