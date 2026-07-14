class c_32_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_32_5;
    c_32_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0xxxz000xz0xz1z00xzxz11x0xzx1xzzzxzzzzzzxzxxxzzzxzxzxzxzzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
