class c_1702161_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702161_6;
    c_1702161_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0z0x11zx1z0xxzx11z10xz0z1010z1xxzzzzxxzxzzxzzzxxzzxzxxxzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
