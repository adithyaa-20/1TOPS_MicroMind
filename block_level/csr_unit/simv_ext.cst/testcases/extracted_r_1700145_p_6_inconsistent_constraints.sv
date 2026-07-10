class c_1700145_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700145_6;
    c_1700145_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x11zx1z1110x0x011x1xz0z1z0101zxzzzzzzxxzxxxzzxxzzzxxzxxxxxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
