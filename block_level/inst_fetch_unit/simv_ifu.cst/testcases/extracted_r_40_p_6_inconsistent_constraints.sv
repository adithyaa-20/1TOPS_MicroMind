class c_40_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_40_6;
    c_40_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x0zx0xz1x0x1zx0x01xx01zxzxzxz0zxxzxxzxxzxzxzxxxzxxzxzzxxzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
