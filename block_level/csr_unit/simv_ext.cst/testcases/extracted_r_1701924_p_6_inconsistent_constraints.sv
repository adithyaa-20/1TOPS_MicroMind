class c_1701924_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701924_6;
    c_1701924_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xz01xx1z10x0zz1z1000xxzz1z0z10zxzxzzzzzzxxzzzzzxxxxzzzxxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
