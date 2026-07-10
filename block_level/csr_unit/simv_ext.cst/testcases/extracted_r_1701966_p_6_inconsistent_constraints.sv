class c_1701966_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701966_6;
    c_1701966_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx1z1100101x001x101z1x0z0xzzz1zxzzxxxxxzzzxxzxzxzzzzxxzzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
