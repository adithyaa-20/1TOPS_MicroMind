class c_1700663_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700663_6;
    c_1700663_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xz1xz010x0z1z0x11x011110z0x1xxzzxxzzzzxzzzzzzxxzzzxzzzxzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
