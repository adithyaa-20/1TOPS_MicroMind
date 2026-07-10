class c_1701272_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701272_6;
    c_1701272_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z10z0xx000111xz0xxxxx10xz0zxz1x0xxxxxxxxxzzzxxxzzzzxzzzxzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
