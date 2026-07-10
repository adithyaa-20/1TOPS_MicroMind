class c_1703526_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703526_6;
    c_1703526_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz01zx0x1001zz110x01z1xzzx00xz0zxzxxxzzzzzzzzxxxxxxzzxxxxxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
