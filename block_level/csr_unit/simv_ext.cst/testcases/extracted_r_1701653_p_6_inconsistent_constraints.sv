class c_1701653_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701653_6;
    c_1701653_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz1xx0x1x0xz1xx110xz00x11z0z10x0xxzzzxzxxzzzxxxzxzzxzxzxxzzzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
