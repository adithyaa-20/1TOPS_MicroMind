class c_151_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_151_5;
    c_151_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz0zxz1z1xx0xz01x101x001xxx1zx1zxxzxxzzxzxzxxxzzxxzxzzxxzxxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
