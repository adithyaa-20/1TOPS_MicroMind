class c_1701540_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701540_6;
    c_1701540_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1000xxzx1x00110xz1xx00z0zx1z0x0zxzxzzxzzzxzzzzzzxzzxzzxxzzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
