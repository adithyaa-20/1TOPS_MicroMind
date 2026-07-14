class c_390_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_390_5;
    c_390_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z1xz0xzx11x11z00zxz0zxx1zz000xzzzzxzxxxzxxzzzzzzxzzzxzxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
