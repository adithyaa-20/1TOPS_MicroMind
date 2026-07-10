class c_1702837_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702837_6;
    c_1702837_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1010zxzzzzzx0xx00x1z1xz01xz000xzzxzxxzzzzzzxzxxxxxxxzxzzzzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
