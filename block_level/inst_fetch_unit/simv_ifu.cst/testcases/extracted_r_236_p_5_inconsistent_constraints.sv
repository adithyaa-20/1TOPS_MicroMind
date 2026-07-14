class c_236_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_236_5;
    c_236_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z1zz1zzzx0zz01zzz0010zzzxx011xxzzxzxxzxzxxxzzxxzxzxzxxxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
