class c_1702434_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702434_6;
    c_1702434_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0x1zx1xz0zx1x1x00zxx0x00zxz111xxzzxzxzxxzxzxxxxzzzzxxzxxxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
