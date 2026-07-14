class c_180_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_180_5;
    c_180_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z101z1x011x0xzzz0zz0110xz011zzxxxxzxzxxzxxxxzzzzxxzxzzzzxxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
