class c_1700274_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700274_6;
    c_1700274_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx0x1x001z0z1xzz0xzx0100111x00x1zzxxxzxxxzzxzzxzzxxxzzxzzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
